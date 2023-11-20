data "google_service_account" "tc-tekstack-kps-sa" {
  account_id = local.sa_name
}

resource "google_cloudbuild_trigger" "app-to-docker-build-trigger" {
  for_each = { for key, project in var.apps_to_docker_build : project.app_name => project }

  name        = join("", ["kps-docker-build-", each.value.app_name])
  description = "Trigger that will listen to changes on ${join("", [each.value.repository])} master branch and start a docker build right after some code is merged."
  location    = local.region

  service_account = data.google_service_account.tc-tekstack-kps-sa.id

  trigger_template {
    branch_name = each.value.branch
    repo_name   = each.value.repository
  }

  git_file_source {
    path      = "cloudbuild.yml"
    repo_type = "CLOUD_SOURCE_REPOSITORIES"
  }

  substitutions = {
    _APP_NAME   = each.value.app_name
    _DOCKERFILE = each.value.dockerfile
    _REGISTRY   = each.value.registry
    _REGION     = local.region
  }
}
