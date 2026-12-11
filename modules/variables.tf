variable "location" {
  type        = string
  description = "Infrastructure location"
}

variable "environments" {
  type        = string
  description = "Development environment where the application is deployed to"
}

variable "aks_node_count" {
  type        = number
  description = "Number of nodes for the development aks cluster"
}

variable "kubernetes_version" {
  type        = string
  description = "Kubernetes version"
}

variable "app_subnet_cidr" {
  type        = string
  description = "application subnet cidr"
}

variable "aks_subnet_cidr" {
  type        = string
  description = "aks subnet cidr"
}

variable "vnet_cidr" {
  type        = string
  description = "vnet subnet cidr"
}

variable "aks_vm_size" {
  type        = string
  description = "VM size for the AKS cluster"
}

variable "project_name" {
  type        = string
  description = "Name of the project"
}

variable "public_subnet_cidr" {
  type    = string
  default = "10.10.0.0/24"
}

variable "db_subnet_cidr" {
  type    = string
  default = "10.10.3.0/24"
}

variable "allowed_ssh_cidr" {
  type    = string
  default = "0.0.0.0/0"
}

variable "vm_size" {
  type    = string
  default = "Standard_B1s"
}

variable "vm_admin_user" {
  type = string
}

variable "postgres_version" {
  type    = string
  default = "16"
}

variable "db_admin_user" {
  type = string
}

variable "db_storage_mb" {
  type    = number
  default = 32768
}

variable "db_sku_name" {
  type    = string
  default = "B_Standard_B1ms"
}

variable "base_cidr_block" {
  description = "Environment supernet (e.g., 10.0.0.0/12 for Dev, 10.16.0.0/12 for Staging, 10.32.0.0/12 for Prod)"
  type        = string
}

variable "region_index" {
  description = "Zero-based index of the region within the environment (0, 1, 2...)"
  type        = number
  default     = 0
}

variable "db_name_prefix" {
  description = "Base application database name"
  type        = string
  default     = "riya-db"
}

variable "db_name" {
  description = "Name of the database"
  type        = string
}

variable "name_prefix" {
  type        = string
  description = "Short prefix for naming resources (e.g., mob-riya-dev, mob-riya-staging, mob-riya-prod)"
}

variable "postgresql_server_id" {
  type        = string
  description = "ID of the PostgreSQL Flexible Server for private endpoint connectivity"
  default     = null
}

variable "purge_protection_enabled" {
  type        = bool
  description = "Enable Key Vault purge protection (recommended true for prod)"
  default     = false
}

variable "public_network_access_enabled" {
  type        = bool
  description = "Allow public network access on Key Vault (set false once private access/CI runners are ready)"
  default     = false
}

variable "tags" {
  type        = map(string)
  description = "Resource tags"
  default     = {}
}

variable "storage_account_tier" {
  type        = string
  description = "Storage account performance tier (Standard or Premium)"
  default     = "Standard"
}

variable "storage_replication_type" {
  type        = string
  description = "Storage replication type (LRS, GRS, ZRS)"
  default     = "LRS"
}

variable "redis_capacity" {
  type        = number
  description = "Redis cache size capacity"
  default     = 0
}

variable "redis_family" {
  type        = string
  description = "Redis SKU family (C for Basic/Standard, P for Premium)"
  default     = "C"
}

variable "redis_sku_name" {
  type        = string
  description = "Redis SKU name (Basic, Standard, or Premium)"
  default     = "Basic"
}