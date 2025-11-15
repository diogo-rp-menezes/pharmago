terraform {
  required_version = "~> 1.5.0" # Define a versão mínima e máxima compatível do Terraform.
                               # Mantendo a consistência e prevenindo quebras de mudanças não intencionais.

  required_providers {
    # Provedor oficial do Google Cloud. Essencial para provisionar e gerenciar todos os recursos na GCP,
    # conforme a arquitetura de microsserviços do PharmaGo em GKE, Cloud SQL, Pub/Sub, etc.
    # A versão é fixada para garantir estabilidade e evitar regressões inesperadas.
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0" # Utilizando a versão 5.x do provedor Google para acessar os recursos mais recentes e seguros da GCP.
    }

    # Provedor Kubernetes. Usado para interagir e provisionar recursos diretamente no cluster GKE,
    # como Deployments, Services, ConfigMaps, etc., se houver necessidade de automação de alto nível do Kubernetes
    # que não seja tratada por ferramentas como Helm ou controladores nativos do GKE.
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.20" # Versão estável e recente para compatibilidade com o Google Kubernetes Engine (GKE).
    }

    # Provedor Helm. Permite o gerenciamento de pacotes de aplicações (Helm Charts) dentro do GKE.
    # Crucial para implantar e gerenciar componentes como Istio (Service Mesh), Elasticsearch,
    # Prometheus/Grafana e outras aplicações de terceiros ou internas empacotadas.
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.12" # Versão estável para automação de deployments via Helm em GKE.
    }
  }
}