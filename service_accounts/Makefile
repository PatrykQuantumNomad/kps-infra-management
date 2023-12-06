# Makefile to manage the Terraform that manages
# Google groups and service accounts.
#
# Copyright © 2023 Translucent Computing Inc.

SHELL := /usr/bin/env bash

# Variables - Developer Tools
REGISTRY_URL := gcr.io/cloud-foundation-cicd
DOCKER_IMAGE_DEVELOPER_TOOLS := cft/developer-tools
DOCKER_TAG_VERSION_DEVELOPER_TOOLS := 1.17.5


# Variables - TF
TERRAFORM_VERSION = 1.6.3
GOOGLE_PROVIDER_VERSION = 5.8.0
BUCKET_NAME = tc-tekstack-kps-terraform-state-bucket
BUCKET_PREFIX = service_accounts

# Help target to display available commands
.PHONY: help
help:
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

# Generate documentation
.PHONY: docker_generate_docs
docker_generate_docs: ## Generate docs
	docker run --rm -it \
		-v $(CURDIR):/workspace \
		$(REGISTRY_URL)/${DOCKER_IMAGE_DEVELOPER_TOOLS}:${DOCKER_TAG_VERSION_DEVELOPER_TOOLS} \
		/bin/bash -c 'source /usr/local/bin/task_helper_functions.sh && generate_docs'


# Enter docker container for local development
.PHONY: docker_run
docker_run: ## Enter docker container for local development
	docker run --rm -it \
		-e CFT_DISABLE_INIT_CREDENTIALS=yes \
		-e TERRAFORM_VERSION=$(TERRAFORM_VERSION) \
		-e GOOGLE_PROVIDER_VERSION=$(GOOGLE_PROVIDER_VERSION) \
		-e BUCKET_NAME=$(BUCKET_NAME) \
		-e BUCKET_PREFIX=$(BUCKET_PREFIX) \
		-v "$(CURDIR)":/workspace \
		$(REGISTRY_URL)/${DOCKER_IMAGE_DEVELOPER_TOOLS}:${DOCKER_TAG_VERSION_DEVELOPER_TOOLS} \
		/bin/bash
