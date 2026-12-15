# Makefile - entry points for the bank-eod-dwh pipeline.
# Every target is a placeholder until its work package implements it.

.DEFAULT_GOAL := help
.PHONY: help infra up generate backfill run dbt-docs down destroy

help: ## Show available targets
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  %-10s %s\n", $$1, $$2}'

infra: ## Create GCP infrastructure (terraform init + apply)
	@echo "infra: not implemented yet"

up: ## Start Kestra with Docker Compose and load flows
	@echo "up: not implemented yet"

generate: ## Generate EOD files, e.g. make generate START=2026-09-01 END=2026-11-30
	@echo "generate: not implemented yet"

backfill: ## Trigger a Kestra backfill, e.g. make backfill START=... END=...
	@echo "backfill: not implemented yet"

run: ## Run eod_daily for one business date, e.g. make run DATE=2026-09-01
	@echo "run: not implemented yet"

dbt-docs: ## Generate and serve dbt docs
	@echo "dbt-docs: not implemented yet"

down: ## Stop Kestra
	@echo "down: not implemented yet"

destroy: ## Destroy GCP infrastructure (terraform destroy)
	@echo "destroy: not implemented yet"