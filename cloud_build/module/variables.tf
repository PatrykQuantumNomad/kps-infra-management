variable "apps_to_docker_build" {
  description = "List of objects to define the required information to build docker images within Cloud Build."
  type = list(object({
    app_name   = string
    repository = string
    branch     = string
    registry   = string
    dockerfile = string
  }))
}

variable "region" {
  description = "Region which the Trigger must be created"
}