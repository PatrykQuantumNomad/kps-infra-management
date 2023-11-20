# -----------------------------------------------------------------------------
# Makefile for Setting Up Google Cloud for Terraform
# Version: 1.0.0
# Date: 2023-10-31
# -----------------------------------------------------------------------------

# Use bash shell
SHELL := /usr/bin/env bash

# Script to be run
SCRIPT := scripts/manage_sa_bucket.sh

# Root directory
ROOT := ${CURDIR}


.DEFAULT_GOAL := help

# Function to execute script with error handling
define execute_script
    @bash $(ROOT)/$(SCRIPT) $(1) || { echo "Error executing script: $(1)"; exit 1; }
endef


# Help target to display available commands
.PHONY: help
help:
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

# Terraform minimal version to use with this deployment
TF_MIN_VERSION := "1.5.2"

# Validate Terraform version
.PHONY: validate-tf-version
validate-tf-version: ## Checks if correct terraform version is set.
	@echo "Validating Terraform Version..."
	@bash -c '[[ "$$(terraform version | head -n 1)" == *"${TF_MIN_VERSION}"* ]] || { echo "Error: Terraform version ${TF_MIN_VERSION} is required."; exit 1; }'

.PHONY: bind-roles
bind-roles: ## Bind roles to the service account that was previously created. Usage: `make bind-roles`
	@echo "Binding roles to service account..."
	$(call execute_script,bind-roles)

.PHONY: create-sa
create-sa: ## Create service account in GCP. Usage: `make create-sa`
	@echo "Creating Service Account..."
	$(call execute_script,create-sa)

.PHONY: create-bucket
create-bucket: ## Create GCS bucket responsible for storing Terraform state. Usage make `create-bucket`
	@echo "Creating GCS Bucket..."
	$(call execute_script,create-bucket)

.PHONY: create-all
create-all: ## Create both Service Account and GCS bucket to respectively allow terraform to perform its actions and store terraform state. Usage `make create-all`
	@echo "Creating Service Account and GCS Bucket..."
	$(call execute_script,create-all)

.PHONY: delete-sa
delete-sa: ## Delete service account in GCP. Usage: `make delete-sa`
	@echo "Deleting Service Account..."
	$(call execute_script,delete-sa)

.PHONY: delete-bucket
delete-bucket: ## Delete GCS Bucket in GCP. Usage: `make delete-bucket`
	@echo "Deleting GCS Bucket..."
	$(call execute_script,delete-bucket)

.PHONY: delete-all
delete-all: ## Delete Service Account and GCS Bucket within GCP. Usage `make delete-all`
	@echo "Deleting Service Account and GCS Bucket..."
	$(call execute_script,delete-all)

.PHONY: validate-bins
validate-bins: ## Validate if required binaries are installed in the system. Usage `make validate-bins`.
	$(call execute_script,validate-bins)