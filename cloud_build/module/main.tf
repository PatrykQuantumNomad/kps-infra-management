data "terraform_remote_state" "tc_tekstack_cloud_build_sa" {
  backend = "gcs"

  config = {
   bucket = local.state_bucket_name
   prefix = "atlantis/prod/iam/cloud-build"
  }

}

resource "google_cloudbuild_trigger" "docker_build_app_triggers" {
  for_each = { for key, project in var.apps_to_docker_build : project.app_name => project }

  name        = join("", ["kps-docker-build-", each.value.app_name])
  description = "Trigger that will listen to changes on ${join("", [each.value.repository])}"
  location    = var.region

  service_account = data.terraform_remote_state.tc_tekstack_cloud_build_sa.outputs.service_account.id

  trigger_template {
    branch_name = each.value.branch
    repo_name   = each.value.repository
  }

  git_file_source {
    path      = "cloudbuild.yaml"
    repo_type = "CLOUD_SOURCE_REPOSITORIES"
  }

  substitutions = {
    _APP_NAME   = each.value.app_name
    _DOCKERFILE = each.value.dockerfile
    _REGISTRY   = each.value.registry
  }
}
