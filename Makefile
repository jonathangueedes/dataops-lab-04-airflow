SHELL := /bin/bash
.DEFAULT_GOAL := help
.RECIPEPREFIX := >

.PHONY: help venv up test down lint clean

help: ## Show this help
> @grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-10s\033[0m %s\n", $$1, $$2}'

venv: .venv/.installed

.venv/.installed: requirements.txt
> python3 -m venv .venv
> .venv/bin/pip install --quiet --upgrade pip
> .venv/bin/pip install --quiet -r requirements.txt
> @touch .venv/.installed

up: ## Deploy Airflow and mount the DAG/scripts
> bash scripts/up.sh

test: venv ## Verify DAG registration, run, and backfill
> .venv/bin/pytest -q tests

down: ## Remove Airflow resources
> bash scripts/down.sh

lint: ## Validate shell and Python syntax
> bash scripts/lint.sh

clean: ## Remove local venv and runtime data
> rm -rf .venv .runtime
