/**
 * Definition of Terraform variables.
 *
 * Copyright 2023 Translucent Computing Inc.
 * Author: Patryk Golabek
 */

variable "project_id" {
  type = string
  description = "Google Cloud Project ID"
}

variable "group_key" {
  type = string
  description = "The email for the DevOps group."
}

variable "group_managers" {
  type        = list(string)
  description = "List of group managers."
}

variable "group_members_roles" {
  description = "List of group members with their roles"
  type = list(object({
    member = string
    roles  = list(string)
  }))
}

variable "atlantis_service_account" {
  type        = string
  description = "Service account used by Atlantis to execute Terraform."
}
