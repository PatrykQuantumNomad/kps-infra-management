# -----------------------------------------------------------------------------
# Makefile for Setting Up Google Cloud for Terraform
# Version: 1.0.0
# Date: 2023-10-31
# -----------------------------------------------------------------------------

# VARIABLES

# Use bash shell
SHELL := /usr/bin/env bash

# Script to be run
INIT_SCRIPT := scripts/manage_sa_bucket.sh

# Root directory
ROOT := ${CURDIR}

# FUNCTIONS

# To execute script with error handling
define execute_script
    @bash $(ROOT)/$(INIT_SCRIPT) $(1) || { echo "Error executing script: $(1)"; exit 1; }
endef

.DEFAULT_GOAL := help

# Help target to display available commands
.PHONY: help
help:
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

.PHONY: create-bucket
create-bucket: ## Create GCS bucket responsible for storing Terraform state. Usage make `create-bucket`
	@echo "Creating GCS Bucket..."
	$(call execute_script,create-bucket)

.PHONY: delete-bucket
delete-bucket: ## Delete GCS Bucket in GCP. Usage: `make delete-bucket`
	@echo "Deleting GCS Bucket..."
	$(call execute_script,delete-bucket)
