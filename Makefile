# Usage: make plan ENV=dev
ENV ?= dev
DIR := envs/$(ENV)

.PHONY: help init plan apply output fmt validate lint check lock

help:
	@echo "make init|plan|apply|output ENV=dev|staging|prod"
	@echo "make fmt|validate|lint|check|lock"

init:
	terraform -chdir=$(DIR) init

plan: init
	terraform -chdir=$(DIR) plan -out=tfplan

apply:
	terraform -chdir=$(DIR) apply tfplan

output:
	terraform -chdir=$(DIR) output

fmt:
	terraform fmt -recursive

validate:
	@for d in modules/* envs/* bootstrap; do \
		echo "==> $$d"; \
		terraform -chdir=$$d init -backend=false -input=false >/dev/null && \
		terraform -chdir=$$d validate || exit 1; \
	done

lint:
	tflint --init --config $(CURDIR)/.tflint.hcl
	tflint --recursive --config $(CURDIR)/.tflint.hcl

check: fmt validate lint

# Regenerate provider lock files for Mac (local) and Linux (CI).
lock:
	@for d in envs/* bootstrap; do \
		terraform -chdir=$$d providers lock -platform=darwin_arm64 -platform=darwin_amd64 -platform=linux_amd64; \
	done
