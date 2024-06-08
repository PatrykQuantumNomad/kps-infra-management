/**
 * Source repository module variables
 *
 * Copyright 2023 Translucent Computing Inc.
 */

variable "project_id" {
  description = "Project used for resources."
  type        = string
}

variable "location" {
  description = "The Cloud Build location for the trigger."
  type        = string
}

variable "triggers" {
  description = "Cloud Build triggers."
  type = map(object({
    filename        = string
    included_files  = list(string)
    service_account = string
    substitutions   = map(string)
    description     = string
    template = object({
      branch_name = string
      project_id  = string
      tag_name    = string
      repo_name   = string
    })
    git_file_source = object({
      path      = string
      repo_type = string
    })
  }))
  default  = {}
  nullable = false
}
