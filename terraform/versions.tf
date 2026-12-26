# Terraform and provider versions, plus provider configuration.
terraform {
  # 1.16.x branch only (D019).
  required_version = "~> 1.16.0"

  required_providers {
    cloudflare = {
      source = "cloudflare/cloudflare"
      # >= 5.30 is needed for cloudflare_r2_bucket.force_destroy.
      version = "~> 5.30"
    }
    postgresql = {
      source = "cyrilgdn/postgresql"
      # >= 1.26 is needed for write-only role passwords (password_wo).
      version = "~> 1.26"
    }
  }

  # No backend block: state is stored locally in terraform/ and gitignored (D024).
}

# The API token is read from the CLOUDFLARE_API_TOKEN environment variable.
provider "cloudflare" {}

# Connects as the container superuser to manage databases, roles and grants.
provider "postgresql" {
  host            = var.pg_host
  port            = var.pg_port
  database        = "postgres"
  username        = var.pg_admin_user
  password        = var.pg_admin_password
  sslmode         = "disable"
  superuser       = true
  connect_timeout = 15
}