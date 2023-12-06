remote_state {
  backend  = "gcs"
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite"
  }
  config = {
    bucket = get_env("BUCKET_NAME")
    prefix = "${get_env("BUCKET_PREFIX")}"
  }
}

generate "versions" {
  path      = "versions.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
terraform {
  required_version = "${get_env("TERRAFORM_VERSION")}"

  required_providers {
    google = {
      version = "${get_env("GOOGLE_PROVIDER_VERSION")}"
    }
    google-beta = {
        version = "${get_env("GOOGLE_PROVIDER_VERSION")}"
    }
  }
}
EOF
}
