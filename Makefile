# Makefile - entry points for the bank-eod-dwh pipeline.
# Recipes start with ">" instead of a TAB, so copy/paste cannot break them.
.RECIPEPREFIX := >

# Load .env (if present) and export every variable to recipes,
# so docker compose, terraform and psql all see the same settings.
ifneq (,$(wildcard .env))
include .env
export
endif

# Terraform reads input variables from TF_VAR_<name>; map them from .env names.
TF := terraform -chdir=terraform
export TF_VAR_cloudflare_account_id = $(R2_ACCOUNT_ID)
export TF_VAR_r2_bucket_name        = $(R2_BUCKET)
export TF_VAR_pg_host               = $(PG_HOST)
export TF_VAR_pg_port               = $(PG_PORT)
export TF_VAR_pg_database           = $(PG_DATABASE)
export TF_VAR_pg_admin_user         = $(POSTGRES_ADMIN_USER)
export TF_VAR_pg_admin_password     = $(POSTGRES_ADMIN_PASSWORD)
export TF_VAR_pipeline_role         = $(PG_PIPELINE_USER)
export TF_VAR_pipeline_password     = $(PG_PIPELINE_PASSWORD)
export TF_VAR_analyst_role          = $(PG_ANALYST_USER)
export TF_VAR_analyst_password      = $(PG_ANALYST_PASSWORD)

.DEFAULT_GOAL := help
.PHONY: help db-up db-down psql-admin psql-pipeline psql-analyst \
        tf-init infra plan destroy up generate backfill run dbt-docs down

help: ## Show available targets
> @grep -E '^[a-zA-Z_-]+:.*?## ' Makefile | awk 'BEGIN {FS = ":.*?## "}; {printf "  %-14s %s\n", $$1, $$2}'

# --- Local PostgreSQL warehouse ---------------------------------------------

db-up: ## Start the Postgres container and wait until it is healthy
> docker compose up -d --wait postgres

db-down: ## Stop the Postgres container (data volume is kept)
> docker compose stop postgres

psql-admin: ## Open psql as the container superuser
> docker compose exec postgres psql -U "$$POSTGRES_ADMIN_USER" -d postgres

# -h postgres forces a TCP connection, so the role's password is really checked.
psql-pipeline: ## Open psql on bank_dwh as role pipeline
> @PGPASSWORD="$$PG_PIPELINE_PASSWORD" docker compose exec -e PGPASSWORD postgres \
>   psql -h postgres -U "$$PG_PIPELINE_USER" -d "$$PG_DATABASE"

psql-analyst: ## Open psql on bank_dwh as role analyst
> @PGPASSWORD="$$PG_ANALYST_PASSWORD" docker compose exec -e PGPASSWORD postgres \
>   psql -h postgres -U "$$PG_ANALYST_USER" -d "$$PG_DATABASE"

# --- Infrastructure (Terraform) ---------------------------------------------
# -parallelism=1: grants on the same database run one by one, avoiding
# "tuple concurrently updated" errors from Postgres.

tf-init:
> $(TF) init -input=false

plan: db-up tf-init ## Show the Terraform plan (starts Postgres first)
> $(TF) plan -parallelism=1

infra: db-up tf-init ## Start Postgres, then terraform init + apply
> $(TF) apply -parallelism=1

destroy: db-up tf-init ## Destroy bucket (with objects) and warehouse objects, then stop Postgres
> $(TF) destroy -parallelism=1
> @printf "Also delete the Postgres data volume (ALL local data)? [y/N] "; read ans; if [ "$$ans" = "y" ]; then docker compose down -v; else docker compose down; fi

# --- Later work packages ----------------------------------------------------

up: ## Start Kestra with Docker Compose and load flows (WP08)
> @echo "up: not implemented yet"

generate: ## Generate EOD files, e.g. make generate START=2026-09-01 END=2026-11-30 (WP03)
> @echo "generate: not implemented yet"

backfill: ## Trigger a Kestra backfill, e.g. make backfill START=... END=... (WP08)
> @echo "backfill: not implemented yet"

run: ## Run eod_daily for one business date, e.g. make run DATE=2026-09-01 (WP08)
> @echo "run: not implemented yet"

dbt-docs: ## Generate and serve dbt docs (WP05+)
> @echo "dbt-docs: not implemented yet"

down: ## Stop Kestra (WP08)
> @echo "down: not implemented yet"