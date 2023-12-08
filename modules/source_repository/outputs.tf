/**
 * Outputs for Source repository module
 *
 * Copyright 2023 Translucent Computing Inc.
 */

output "cloud_build_triggers" {
  description = "Details of the Cloud Build triggers."
  value = {
    for key, trigger in google_cloudbuild_trigger.default : key => {
      id              = trigger.id
      project         = trigger.project
      location        = trigger.location
      name            = trigger.name
      description     = trigger.description
    }
  }
}
