# Terraform Module: Cloud Build Triggers

This Terraform module creates Cloud Build triggers for building Docker images based on specified applications.

## Usage

```hcl
inputs = {
  apps_to_docker_build = [
    {
      app_name   = "app1",
      repository = "https://github.com/org/app1.git",
      branch     = "main",
      registry   = "gcr.io/project-id/app1",
      dockerfile = "Dockerfile.app1",
    },
    {
      app_name   = "app2",
      repository = "https://github.com/org/app2.git",
      branch     = "dev",
      registry   = "gcr.io/project-id/app2",
      dockerfile = "Dockerfile.app2",
    },
    # Add more applications as needed
  ]
  region = "northamerica-northeast2"
}
```
## Inputs
- `region`: location where the Trigger will be created
- `apps_to_docker_build` (type: `list(map)`): A list of maps where each map represents an application and its Docker build configuration:
    - app_name (type: string): The name of the application.
    - repository (type: string): The URL of the Git repository.
    - branch (type: string): The Git branch to trigger builds on.
    - registry (type: string): The container registry to push Docker images to.
    - dockerfile (type: string): The path to the Dockerfile for the application.

## Outputs
This module does not expose any outputs.

## Requirements
Terraform version 1.5.2 or newer
Google Cloud provider plugin

