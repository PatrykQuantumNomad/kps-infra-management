/**
 * Source repository module resources
 *
 * Copyright 2023 Translucent Computing Inc.
 */

resource "google_cloudbuild_trigger" "default" {
  for_each        = coalesce(var.triggers, {})
  project         = var.project_id
  location        = var.location
  name            = join("", ["kps-cloud-build-", each.key])
  description     = "Cloud Build trigger that will listen to changes on ${join("", [try(each.value.template.repo_name, null)])}"
  filename        = each.value.filename
  included_files  = each.value.included_files
  service_account = each.value.service_account
  substitutions   = each.value.substitutions
  trigger_template {
    project_id  = try(each.value.template.project_id, var.project_id)
    branch_name = try(each.value.template.branch_name, null)
    repo_name   = try(each.value.template.repo_name, null)
    tag_name    = try(each.value.template.tag_name, null)
  }
}
