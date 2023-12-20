# KPS Project Init

This folder contains the setup for the KPS IaC project.
It creates the GCS bucket where the Terraform state will be store for the KPS project.

## Prerequisites

Use developer tools to run this project.
Log in wth gcloud credentials to execute the scripts.

```bash
gcloud auth login
```

## Usage

Use the Makefile to execute the commands.

- `make create-bucket`: Creates a GCS bucket responsible for storing Terraform state.
- `make delete-bucket`: Deletes the GCS Bucket in GCP.
