variable "gcp_project_id" {
  description = "The GCP project ID to deploy resources into."
  type        = string
}

variable "gcp_region" {
  description = "The primary GCP region for all deployments (e.g., southamerica-east1)."
  type        = string
  default     = "southamerica-east1" # São Paulo, Brazil - aligned with project vision
}

variable "gcp_zones" {
  description = "A list of GCP zones within the primary region for multi-zone deployments. Essential for high availability and resilience."
  type        = list(string)
  default     = ["southamerica-east1-b", "southamerica-east1-c"] # Multi-zone for resilience
}

variable "environment" {
  description = "The deployment environment (e.g., dev, staging, prod). Used for resource naming and configuration differentiation."
  type        = string
  default     = "dev"
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "The environment must be one of 'dev', 'staging', or 'prod'."
  }
}

variable "resource_prefix" {
  description = "A common prefix for all deployed resources to ensure unique and identifiable naming."
  type        = string
  default     = "pharma-go"
}

# --- Network Variables ---
variable "vpc_network_name" {
  description = "The name of the Virtual Private Cloud (VPC) network."
  type        = string
  default     = "pharma-go-vpc"
}

variable "vpc_subnet_name" {
  description = "The name of the primary subnet within the VPC network."
  type        = string
  default     = "pharma-go-subnet"
}

# --- GKE Cluster Variables ---
variable "gke_cluster_name" {
  description = "The name of the Google Kubernetes Engine (GKE) cluster."
  type        = string
  default     = "pharma-go-cluster"
}

variable "gke_node_machine_type" {
  description = "The machine type for GKE worker nodes (e.g., e2-medium, e2-standard-2). Chosen for balance of cost and performance for MVP."
  type        = string
  default     = "e2-standard-2"
}

variable "gke_node_disk_size_gb" {
  description = "The disk size (in GB) for GKE worker nodes."
  type        = number
  default     = 50
}

variable "gke_min_node_count" {
  description = "The minimum number of nodes for each GKE node pool. Defines the baseline capacity."
  type        = number
  default     = 1
}

variable "gke_max_node_count" {
  description = "The maximum number of nodes for each GKE node pool. Allows for horizontal scaling based on demand."
  type        = number
  default     = 3
}

variable "gke_kubernetes_version" {
  description = "The desired Kubernetes version for the GKE cluster (e.g., '1.27' or '1.28')."
  type        = string
  default     = "1.27" # Use a stable, recent version
}

# --- Cloud SQL for PostgreSQL Variables ---
variable "sql_instance_name" {
  description = "The name of the Cloud SQL for PostgreSQL instance."
  type        = string
  default     = "pharma-go-pgsql"
}

variable "sql_database_name" {
  description = "The name of the primary database within the Cloud SQL instance for the application."
  type        = string
  default     = "pharma_go_db"
}

variable "sql_user_name" {
  description = "The username for the Cloud SQL database."
  type        = string
  default     = "app_user"
}

variable "sql_user_password" {
  description = "The password for the Cloud SQL database user. **CRITICAL:** Use Google Secret Manager or similar for production."
  type        = string
  sensitive   = true # Mark as sensitive to prevent logging
}

variable "sql_tier" {
  description = "The machine type for the Cloud SQL instance (e.g., db-f1-micro, db-g1-small, db-custom-2-4096)."
  type        = string
  default     = "db-g1-small" # Sufficient for MVP, scalable later
}

# --- Cloud Memorystore for Redis Variables ---
variable "redis_instance_name" {
  description = "The name of the Cloud Memorystore for Redis instance."
  type        = string
  default     = "pharma-go-redis"
}

variable "redis_memory_size_gb" {
  description = "The memory size (in GB) for the Redis instance. Chosen for MVP caching needs."
  type        = number
  default     = 1
}

# --- Artifact Registry Variables ---
variable "artifact_registry_repo_name" {
  description = "The name for the Google Artifact Registry repository for Docker images."
  type        = string
  default     = "pharma-go-docker-repo"
}

# --- Service Account Variables ---
variable "gke_service_account_name" {
  description = "The name of the Google Service Account for GKE nodes and default pods."
  type        = string
  default     = "pharma-go-gke-sa"
}

# --- Security Variables ---
variable "allowed_ip_ranges" {
  description = "List of IP CIDR ranges that are allowed to access certain resources (e.g., Cloud SQL). For production, this should be highly restricted."
  type        = list(string)
  default     = ["0.0.0.0/0"] # WARNING: This is too permissive for production. Restrict as much as possible.
}