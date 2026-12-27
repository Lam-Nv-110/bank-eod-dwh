# Input variables. Values come from .env through TF_VAR_* (set by the Makefile).
# Defaults follow contracts.md v2, section 2.

# --- Cloudflare R2 ---------------------------------------------------------

variable "cloudflare_account_id" {
  description = "Cloudflare account ID that owns the R2 bucket (.env R2_ACCOUNT_ID)."
  type        = string
}

variable "r2_bucket_name" {
  description = "Name of the data lake bucket."
  type        = string
  default     = "bank-eod-lake"
}

variable "r2_location" {
  description = "R2 location hint."
  type        = string
  default     = "apac"
}

# --- PostgreSQL connection (admin) -----------------------------------------

variable "pg_host" {
  description = "Host of the local Postgres container."
  type        = string
  default     = "localhost"
}

variable "pg_port" {
  description = "Port of the local Postgres container."
  type        = number
  default     = 5432
}

variable "pg_admin_user" {
  description = "Container superuser used by Terraform."
  type        = string
  default     = "postgres"
}

variable "pg_admin_password" {
  description = "Password of the container superuser (.env POSTGRES_ADMIN_PASSWORD)."
  type        = string
  sensitive   = true
  ephemeral   = true
}

# --- Warehouse objects -----------------------------------------------------

variable "pg_database" {
  description = "Warehouse database name."
  type        = string
  default     = "bank_dwh"
}

variable "schemas" {
  description = "Warehouse layers, one schema each."
  type        = list(string)
  default     = ["raw", "staging", "snapshots", "core", "reports"]
}

variable "analyst_schemas" {
  description = "Schemas the analyst role may read."
  type        = list(string)
  default     = ["core", "reports"]
}

variable "pipeline_role" {
  description = "Login role for ingestion scripts and dbt."
  type        = string
  default     = "pipeline"
}

variable "analyst_role" {
  description = "Read-only login role for dashboards and analysts."
  type        = string
  default     = "analyst"
}

variable "pipeline_password" {
  description = "Password of the pipeline role (.env PG_PIPELINE_PASSWORD). Never stored in state."
  type        = string
  sensitive   = true
  ephemeral   = true
}

variable "analyst_password" {
  description = "Password of the analyst role (.env PG_ANALYST_PASSWORD). Never stored in state."
  type        = string
  sensitive   = true
  ephemeral   = true
}