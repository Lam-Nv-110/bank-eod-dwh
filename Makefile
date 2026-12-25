# Makefile - entry points for the bank-eod-dwh pipeline.
# Recipes start with ">" instead of a TAB, so copy/paste cannot break them.
.RECIPEPREFIX := >

# Load .env (if present) and export every variable to recipes,
# so docker compose, terraform and psql all see the same settings.
ifneq (,$(wildcard .env))
include .env
export
endif

.DEFAULT_GOAL := help
.PHONY: help db-up db-down psql-admin psql-pipeline psql-analyst \
        infra plan destroy up generate backfill run dbt-docs down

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

# --- Infrastructure (implemented in step 4) ---------------------------------

infra: ## Start Postgres, then terraform init + apply
> @echo "infra: not implemented yet"

plan: ## Show the Terraform plan
> @echo "plan: not implemented yet"

destroy: ## Empty the bucket, terraform destroy, stop Postgres
> @echo "destroy: not implemented yet"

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