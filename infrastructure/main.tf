```terraform
# main.tf - Infraestrutura como Código (IaC) para o Projeto PharmaGo MVP
#
# Este arquivo provisiona os recursos essenciais do Google Cloud Platform (GCP)
# para o ambiente de Minimum Viable Product (MVP) do PharmaGo.
#
# Adere aos princípios de segurança, observabilidade e conformidade com ANVISA/LGPD
# desde o início, utilizando serviços gerenciados e configurações seguras.
#
# Para um ambiente de produção completo, a modularização (usando sub-pastas como gke/, databases/, etc.)
# será expandida para melhor organização e reusabilidade.

# --- Seção 1: Configuração do Terraform e do Provedor GCP ---

terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0" # Manter uma versão estável do provedor Google
    }
  }
  required_version = ">= 1.0" # Requisito mínimo da versão do Terraform
}

# Configuração do provedor Google Cloud.
# As variáveis 'project_id' e 'region' devem ser definidas via `terraform.tfvars` ou variáveis de ambiente.
provider "google" {
  project = var.project_id
  region  = var.region
}

# --- Seção 2: Recursos de Rede (VPC e Sub-redes) ---
# Uma Virtual Private Cloud (VPC) é a base de rede, isolando a infraestrutura.
# Essencial para segurança e segmentação, conforme exigido por LGPD e melhores práticas de segurança.

resource "google_compute_network" "pharma_go_vpc" {
  name                    = "pharma-go-vpc-${var.env}"
  auto_create_subnetworks = false # Desabilita a criação automática para controle manual
  description             = "VPC para o projeto PharmaGo. Segmentação e isolamento de rede para segurança e conformidade."
  routing_mode            = "REGIONAL" # Define o modo de roteamento regional
}

# Sub-rede principal para o GKE e outros recursos que necessitam de IPs internos.
# A utilização de IPs privados ajuda a reduzir a superfície de ataque.
resource "google_compute_subnetwork" "pharma_go_subnet_gke" {
  name          = "pharma-go-subnet-gke-${var.env}"
  ip_cidr_range = "10.0.0.0/19" # CIDR range para a sub-rede principal
  region        = var.region
  network       = google_compute_network.pharma_go_vpc.id
  description   = "Sub-rede para o cluster GKE e serviços relacionados. IPs privados para segurança."

  # Secondary IP ranges para pods e services do GKE, promovendo melhor isolamento.
  secondary_ip_range {
    range_name    = "pharma-go-gke-pods"
    ip_cidr_range = "10.1.0.0/17" # CIDR range para pods do GKE
  }
  secondary_ip_range {
    range_name    = "pharma-go-gke-services"
    ip_cidr_range = "10.2.0.0/20" # CIDR range para services do GKE
  }
}

# --- Seção 3: Cloud NAT para GKE Privado ---
# GKE com cluster privado requer Cloud NAT para permitir que os nós acessem a internet
# (ex: para baixar imagens de containers, pacotes, ou acessar APIs externas da GCP)
# sem expor os nós diretamente à internet.

resource "google_compute_router" "pharma_go_router" {
  name    = "pharma-go-router-${var.env}"
  region  = var.region
  network = google_compute_network.pharma_go_vpc.id
  description = "Roteador para Cloud NAT no ambiente PharmaGo."
}

resource "google_compute_router_nat" "pharma_go_nat" {
  name                          = "pharma-go-nat-${var.env}"
  router                        = google_compute_router.pharma_go_router.name
  region                        = var.region
  nat_ip_allocate_option        = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"
  log_config {
    enable = true
    filter = "ERRORS_ONLY" # Apenas logs de erro para reduzir custos
  }
  description = "Cloud NAT para permitir saída de tráfego de IPs privados do GKE para a internet."
}

# --- Seção 4: Regras de Firewall ---
# Regras de firewall essenciais para a operação segura do GKE e outros serviços.
# Segmentação de rede é crucial para a segurança e conformidade ANVISA/LGPD.

# Permite SSH nos nós do GKE (acesso limitado a IPs específicos é uma boa prática para produção).
resource "google_compute_firewall" "pharma_go_allow_ssh" {
  name    = "pharma-go-allow-ssh-${var.env}"
  network = google_compute_network.pharma_go_vpc.name
  project = var.project_id
  allow {
    protocol = "tcp"
    ports    = ["22"]
  }
  source_ranges = ["35.235.240.0/20", "130.211.0.0/22", "10.0.0.0/8"] # Exemplo: Cloud Build, Health Checks, ranges internos
  target_tags   = ["gke-node"]
  description   = "Permite SSH nos nós GKE. Revisar 'source_ranges' para ambiente de produção."
}

# Permite tráfego interno dentro da VPC (entre microsserviços, GKE e DBs).
resource "google_compute_firewall" "pharma_go_allow_internal" {
  name    = "pharma-go-allow-internal-${var.env}"
  network = google_compute_network.pharma_go_vpc.name
  project = var.project_id
  allow {
    protocol = "tcp"
    ports    = ["0-65535"]
  }
  allow {
    protocol = "udp"
    ports    = ["0-65535"]
  }
  allow {
    protocol = "icmp"
  }
  source_ranges = ["10.0.0.0/8"] # Todo o tráfego interno da VPC
  description   = "Permite comunicação interna entre recursos na VPC do PharmaGo."
}

# Permite que o GKE acesse o control plane via HTTPS.
resource "google_compute_firewall" "pharma_go_allow_gke_control_plane" {
  name    = "pharma-go-allow-gke-control-plane-${var.env}"
  network = google_compute_network.pharma_go_vpc.name
  project = var.project_id
  allow {
    protocol = "tcp"
    ports    = ["443"]
  }
  source_ranges = ["10.0.0.0/8"] # Exemplo: VMs do GKE, IPs do control plane
  target_tags   = ["gke-node"]
  description   = "Permite comunicação segura do GKE com o plano de controle."
}

# --- Seção 5: Google Kubernetes Engine (GKE) Cluster ---
# O coração da arquitetura de microsserviços. Configurado para alta disponibilidade,
# segurança (cluster privado) e observabilidade (Cloud Logging/Monitoring).
# Istio é habilitado para service mesh, essencial para controle de tráfego, segurança mTLS e observabilidade distribuída.

resource "google_container_cluster" "pharma_go_gke_cluster" {
  name                     = "pharma-go-gke-cluster-${var.env}"
  location                 = var.region # Clusters regionais para maior HA
  project                  = var.project_id
  initial_node_count       = 1
  min_master_version       = "1.27" # Versão estável do Kubernetes
  deletion_protection      = false # Habilitar para produção

  # Configuração de cluster privado para segurança máxima.
  # Impede que os nós do cluster tenham endereços IP públicos.
  private_cluster_config {
    enable_private_endpoint = true
    enable_private_nodes    = true
    master_ipv4_cidr_block  = "172.16.0.0/28" # Range de IP para o control plane
    # master_global_access_config {
    #   enabled = true # Se precisar de acesso global ao control plane
    # }
  }

  ip_allocation_policy {
    cluster_secondary_range_name = google_compute_subnetwork.pharma_go_subnet_gke.secondary_ip_range[0].range_name
    services_secondary_range_name = google_compute_subnetwork.pharma_go_subnet_gke.secondary_ip_range[1].range_name
  }

  network    = google_compute_network.pharma_go_vpc.id
  subnetwork = google_compute_subnetwork.pharma_go_subnet_gke.id

  # Habilitar Istio para funcionalidades de service mesh (mTLS, tracing, roteamento avançado).
  # Crucial para segurança, resiliência e observabilidade em microserviços.
  addons_config {
    istio_config {
      disabled = false
      # istio_auth = "AUTH_MUTUAL_TLS" # Habilitar mTLS rigoroso
    }
    # Horizontal Pod Autoscaling (HPA) e Vertical Pod Autoscaling (VPA) são configurados via deployments no Kubernetes
  }

  # Configurações de logging e monitoramento para observabilidade completa.
  # Essencial para auditoria (ANVISA) e diagnóstico de problemas.
  logging_config {
    enable_components = ["SYSTEM_COMPONENTS", "WORKLOADS"]
  }
  monitoring_config {
    enable_components = ["SYSTEM_COMPONENTS", "WORKLOADS"]
  }

  # Autenticação via Google Groups ou RBAC nativo do Kubernetes.
  # Configurar IAM para permissões granulares nos service accounts.
  release_channel {
    channel = "REGULAR" # Usar canais de lançamento para atualizações gerenciadas
  }

  # Proteção contra DDoS e WAF via Google Cloud Armor para API Gateway
  # A integração direta com o GKE pode ser feita via Ingress Controller (Gateway API)
  # Mas no MVP, o Cloud Armor protegeria o API Gateway (Cloud API Gateway ou Load Balancer externo)
  # que rotearia para o GKE. Não é configurado diretamente aqui.

  # Habilitar o gerenciamento de credenciais de segredos (Secret Manager).
  # Não diretamente configurado aqui, mas o acesso é dado ao service account dos nós.
}

# Pool de nós padrão para o cluster GKE.
# Configurações iniciais para os workers dos microsserviços.
resource "google_container_node_pool" "pharma_go_default_node_pool" {
  name       = "pharma-go-default-node-pool-${var.env}"
  location   = var.region
  cluster    = google_container_cluster.pharma_go_gke_cluster.name
  node_count = var.gke_node_count

  node_config {
    machine_type = var.gke_node_machine_type # Ex: "e2-medium"
    disk_size_gb = 100
    disk_type    = "pd-ssd" # SSDs para melhor performance

    # Escopos OAuth para permitir que os nós acessem outros serviços GCP
    oauth_scopes = [
      "https://www.googleapis.com/auth/cloud-platform" # Acesso amplo, refinar para least privilege em produção
    ]

    # Service Account para os nós do GKE. Deve ter as permissões mínimas necessárias.
    service_account = google_service_account.gke_node_service_account.email
    tags            = ["gke-node"]
    metadata = {
      disable-legacy-endpoints = "true" # Melhoria de segurança
    }
  }

  management {
    auto_repair  = true
    auto_upgrade = true
  }

  autoscaling {
    min_node_count = var.gke_min_node_count
    max_node_count = var.gke_max_node_count
  }
}

# --- Seção 6: Google Cloud SQL para PostgreSQL ---
# Banco de dados relacional principal. Configuramos para alta disponibilidade (multi-zona),
# backups automáticos e acesso via IP privado para segurança.
# Conformidade LGPD exige integridade e segurança dos dados.

resource "google_sql_database_instance" "pharma_go_postgresql_instance" {
  name             = "pharma-go-db-pg-${var.env}"
  database_version = "POSTGRES_14" # Usar uma versão LTS estável
  project          = var.project_id
  region           = var.region

  settings {
    tier = var.sql_database_tier # Ex: "db-f1-micro", "db-g1-small" para MVP
    disk_size = 50 # GB
    disk_type = "SSD"
    # Multi-zona para alta disponibilidade (HA) e recuperação de desastres (DR).
    # Essencial para a resiliência do PharmaGo e conformidade ANVISA.
    availability_type = "REGIONAL" # Equivalente a multi-zona para HA no GCP

    ip_configuration {
      ipv4_enabled = false # Desabilitar IP público para máxima segurança
      private_network = google_compute_network.pharma_go_vpc.id # Conexão via rede privada
    }

    backup_configuration {
      enabled            = true
      start_time         = "03:00" # Horário de backup (UTC)
      binary_log_enabled = true # Necessário para point-in-time recovery
      location           = var.region
    }

    maintenance_window {
      day  = 7 # Domingo
      hour = 2 # 2 AM (UTC)
    }

    # Logging: Cloud SQL envia logs para o Cloud Logging automaticamente.
    # Essential para trilhas de auditoria (ANVISA).
    # flag {
    #   name  = "cloudsql.enable_pg_audit"
    #   value = "on" # Considerar habilitar pg_audit para auditoria de acesso a dados
    # }
  }

  deletion_protection_enabled = false # Habilitar para produção
  root_password               = var.db_root_password
}

# Database user para aplicações.
resource "google_sql_user" "pharma_go_db_user" {
  name     = var.db_user
  instance = google_sql_database_instance.pharma_go_postgresql_instance.name
  password = var.db_password
  host     = "%" # Considerar restringir o host para o GKE Service Account
}

# Cria o banco de dados principal.
resource "google_sql_database" "pharma_go_main_db" {
  name     = var.db_name
  instance = google_sql_database_instance.pharma_go_postgresql_instance.name
  charset  = "UTF8"
  collation = "en_US.UTF8"
}

# --- Seção 7: Google Cloud Memorystore for Redis ---
# Cache distribuído para alta performance e redução da carga sobre o banco de dados.
# Essencial para garantir uma experiência de usuário fluida.

resource "google_redis_instance" "pharma_go_redis_cache" {
  name           = "pharma-go-redis-cache-${var.env}"
  tier           = "BASIC" # Para MVP, pode ser BASIC. Para produção, considerar STANDARD_HA.
  memory_size_gb = 1 # GB, ajustar conforme a necessidade
  region         = var.region
  project        = var.project_id
  connect_mode   = "DIRECT_PEERING" # Conexão direta via VPC para segurança
  location_id    = var.redis_zone # Zona específica dentro da região
  display_name   = "PharmaGo Redis Cache"

  # Conecta o Redis à mesma VPC que o GKE.
  authorized_network = google_compute_network.pharma_go_vpc.id
}

# --- Seção 8: Google Cloud Pub/Sub ---
# Message Broker para comunicação assíncrona e desacoplada entre microsserviços.
# Garante resiliência e integridade em cenários de alta carga e suporta rastreabilidade de eventos (ANVISA).

resource "google_pubsub_topic" "pharma_go_events_topic" {
  name    = "pharma-go-events-topic-${var.env}"
  project = var.project_id
  labels  = {
    env = var.env
  }
  # Configurar retenção de mensagens para auditoria (ANVISA/LGPD)
  message_storage_policy {
    allowed_persistence_regions = [var.region] # Restringir a região para conformidade de dados
  }
}

# Exemplo de uma subscription para um microsserviço (ex: Notificações)
resource "google_pubsub_subscription" "pharma_go_notification_sub" {
  name                        = "pharma-go-notification-sub-${var.env}"
  topic                       = google_pubsub_topic.pharma_go_events_topic.name
  ack_deadline_seconds        = 20
  message_retention_duration  = "604800s" # 7 dias de retenção de mensagem para auditoria/reprocessamento
  expiration_policy {
    ttl = "" # Nunca expira para mensagens críticas
  }
  push_config {
    # Não há push_endpoint definido para pull subscriptions.
    # Para push, seria necessário um endpoint HTTPS para o microsserviço.
  }
  project = var.project_id
  labels  = {
    service = "notification-service"
    env     = var.env
  }
}

# --- Seção 9: Google Cloud Storage Bucket ---
# Armazenamento de objetos para logs, backups de aplicação, ativos estáticos (imagens de produtos), etc.
# Configurado para durabilidade, versionamento e segurança.

resource "google_storage_bucket" "pharma_go_assets_bucket" {
  name          = "${var.project_id}-pharma-go-assets-${var.env}" # Nome único globalmente
  location      = var.region # Localização para conformidade de dados (LGPD)
  project       = var.project_id
  force_destroy = true # Para MVP, permite exclusão fácil. Desabilitar em produção.
  uniform_bucket_level_access = true # Garante controle de acesso uniforme

  versioning {
    enabled = true # Essencial para recuperação de dados e trilhas de auditoria
  }

  lifecycle_rule {
    action {
      type = "Delete"
    }
    condition {
      age = 365 # Exclui objetos após 365 dias (adaptar para LGPD/retenção de logs)
    }
  }

  # Criptografia padrão para todos os objetos no bucket.
  # Proteção de dados em repouso.
  encryption {
    default_kms_key_name = var.kms_key_name # Referenciar uma KMS Key (se definido)
  }

  labels = {
    env = var.env
  }
}

# --- Seção 10: IAM - Service Accounts e Permissões ---
# Gerenciamento de Identidade e Acesso (IAM) para garantir o princípio do menor privilégio.
# Cada serviço deve ter seu próprio Service Account com permissões mínimas.
# Crucial para segurança e conformidade LGPD/ANVISA.

# Service Account para os nós do GKE.
resource "google_service_account" "gke_node_service_account" {
  account_id   = "pharma-go-gke-node-sa-${var.env}"
  display_name = "Service Account for GKE Nodes in PharmaGo ${var.env}"
  project      = var.project_id
}

# Permissões para o Service Account dos nós do GKE.
# Definir roles específicas para os serviços que os nós precisarão acessar.
# Exemplo: Ler imagens do Artifact Registry, publicar logs.
resource "google_project_iam_member" "gke_node_logging_writer" {
  project = var.project_id
  role    = "roles/logging.logWriter" # Permissão para escrever logs no Cloud Logging
  member  = "serviceAccount:${google_service_account.gke_node_service_account.email}"
}

resource "google_project_iam_member" "gke_node_monitoring_writer" {
  project = var.project_id
  role    = "roles/monitoring.metricWriter" # Permissão para escrever métricas no Cloud Monitoring
  member  = "serviceAccount:${google_service_account.gke_node_service_account.email}"
}

resource "google_project_iam_member" "gke_node_gcs_reader" {
  project = var.project_id
  role    = "roles/storage.objectViewer" # Para que os nós possam ler objetos do bucket
  member  = "serviceAccount:${google_service_account.gke_node_service_account.email}"
}

# Service Account para microsserviços (ex: service account padrão do GKE é usado
# ou SA específica por Deployment). Este seria um exemplo para um microsserviço.
resource "google_service_account" "pharma_go_app_service_account" {
  account_id   = "pharma-go-app-sa-${var.env}"
  display_name = "Service Account for PharmaGo Applications ${var.env}"
  project      = var.project_id
}

# Exemplo de permissões para o service account da aplicação (precisaria ser mais granular por serviço)
resource "google_project_iam_member" "pharma_go_app_pubsub_publisher" {
  project = var.project_id
  role    = "roles/pubsub.publisher"
  member  = "serviceAccount:${google_service_account.pharma_go_app_service_account.email}"
}

resource "google_project_iam_member" "pharma_go_app_cloudsql_client" {
  project = var.project_id
  role    = "roles/cloudsql.client"
  member  = "serviceAccount:${google_service_account.pharma_go_app_service_account.email}"
}


# --- Seção 11: Variáveis de Entrada (Definidas em variables.tf) ---
# As variáveis abaixo são referenciadas neste arquivo e devem ser definidas
# em `variables.tf` para flexibilidade e reutilização.

variable "project_id" {
  description = "ID do projeto Google Cloud."
  type        = string
}

variable "region" {
  description = "Região principal do GCP para deploy dos recursos."
  type        = string
  default     = "southamerica-east1" # São Paulo
}

variable "env" {
  description = "Ambiente de deployment (e.g., dev, staging, prod, mvp)."
  type        = string
  default     = "mvp"
}

variable "gke_node_count" {
  description = "Número inicial de nós para o pool de nós padrão do GKE."
  type        = number
  default     = 2 # Para MVP
}

variable "gke_min_node_count" {
  description = "Número mínimo de nós para o autoscaler do GKE."
  type        = number
  default     = 1
}

variable "gke_max_node_count" {
  description = "Número máximo de nós para o autoscaler do GKE."
  type        = number
  default     = 5 # Para MVP
}

variable "gke_node_machine_type" {
  description = "Tipo de máquina para os nós do GKE."
  type        = string
  default     = "e2-medium" # Balanceado para CPU/Memória
}

variable "sql_database_tier" {
  description = "Tier da instância do Cloud SQL (ex: db-f1-micro, db-g1-small)."
  type        = string
  default     = "db-f1-micro" # Mais econômico para MVP
}

variable "db_name" {
  description = "Nome do banco de dados PostgreSQL."
  type        = string
  default     = "pharmago_main_db"
}

variable "db_user" {
  description = "Nome do usuário do banco de dados PostgreSQL."
  type        = string
  default     = "pharma_go_app_user"
}

variable "db_password" {
  description = "Senha para o usuário do banco de dados PostgreSQL. ATENÇÃO: Use Secret Manager em produção!"
  type        = string
  sensitive   = true
}

variable "db_root_password" {
  description = "Senha para o usuário root do banco de dados PostgreSQL. ATENÇÃO: Use Secret Manager em produção!"
  type        = string
  sensitive   = true
}

variable "redis_zone" {
  description = "Zona dentro da região para a instância do Memorystore for Redis."
  type        = string
  default     = "southamerica-east1-b" # Escolher uma zona dentro da região
}

variable "kms_key_name" {
  description = "Nome do recurso da chave KMS para criptografia de buckets (opcional para MVP, mas essencial para produção)."
  type        = string
  default     = null # Definir quando KMS for configurado
}


# --- Seção 12: Saídas (Outputs) ---
# Valores importantes que podem ser usados por outras configurações ou para acesso.

output "gke_cluster_name" {
  description = "Nome do cluster GKE."
  value       = google_container_cluster.pharma_go_gke_cluster.name
}

output "gke_cluster_endpoint" {
  description = "Endpoint do cluster GKE (IP do control plane)."
  value       = google_container_cluster.pharma_go_gke_cluster.endpoint
}

output "sql_instance_connection_name" {
  description = "Nome de conexão da instância do Cloud SQL para uso com o Cloud SQL Proxy."
  value       = google_sql_database_instance.pharma_go_postgresql_instance.connection_name
}

output "sql_private_ip_address" {
  description = "Endereço IP privado da instância do Cloud SQL."
  value       = google_sql_database_instance.pharma_go_postgresql_instance.private_ip_address
}

output "redis_host" {
  description = "Endpoint de conexão para a instância do Cloud Memorystore for Redis."
  value       = google_redis_instance.pharma_go_redis_cache.host
}

output "pharma_go_assets_bucket_name" {
  description = "Nome do bucket de armazenamento para ativos do PharmaGo."
  value       = google_storage_bucket.pharma_go_assets_bucket.name
}

output "pharma_go_events_topic_name" {
  description = "Nome do tópico principal do Pub/Sub para eventos do PharmaGo."
  value       = google_pubsub_topic.pharma_go_events_topic.name
}

```