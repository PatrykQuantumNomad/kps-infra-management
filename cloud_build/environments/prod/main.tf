/**
 * Main resources for Cloud Build.
 *
 * Copyright 2023 Translucent Computing Inc.
 */

# Retrieve artifact registry from TF state
data "terraform_remote_state" "artifact_registry" {
  backend = "gcs"
  config = {
    bucket = var.data_ar_bucket
    prefix = var.data_ar_bucket_prefix
  }
}

# Retrieve Ingress from TF state
data "terraform_remote_state" "ingress" {
  backend = "gcs"
  config = {
    bucket = var.data_ingress_bucket
    prefix = var.data_ingress_bucket_prefix
  }
}

# Retrieve Ingress from TF state
data "terraform_remote_state" "certs" {
  backend = "gcs"
  config = {
    bucket = var.data_certs_bucket
    prefix = var.data_certs_bucket_prefix
  }
}

# Retrieve VPC from TF state
data "terraform_remote_state" "vpc" {
  backend = "gcs"
  config = {
    bucket = var.data_vpc_bucket
    prefix = var.data_vpc_bucket_prefix
  }
}

locals {

  kubert_cluster_name   = "tc-tekstack-kps-prod-cluster"
  kubert_cluster_region = "northamerica-northeast2"
  kubert_cluster_zone   = "northamerica-northeast2-a"

  # Image names
  image_developer_tools    = "${data.terraform_remote_state.artifact_registry.outputs.image_path}/developer-tools"
  image_atlantis_vm        = "${data.terraform_remote_state.artifact_registry.outputs.image_path}/atlantis-vm"
  image_kube_job           = "${data.terraform_remote_state.artifact_registry.outputs.image_path}/kube-job"
  image_vault_pki_exporter = "${data.terraform_remote_state.artifact_registry.outputs.image_path}/vault-pki-exporter"
  image_popeye             = "${data.terraform_remote_state.artifact_registry.outputs.image_path}/popeye"
  image_command_runner     = "${data.terraform_remote_state.artifact_registry.outputs.image_path}/command-runner"
  image_helm_builder       = "${data.terraform_remote_state.artifact_registry.outputs.image_path}/helm-builder"
}

# Create service account for the cloud build triggers
module "cb_sa" {
  source     = "../../../modules/iam_service_account"
  project_id = var.project_id
  name       = "tc-tekstack-kps-cb-sa"
  iam_project_roles = {
    "${var.project_id}" = [
      "roles/cloudbuild.builds.builder",
      "roles/iam.serviceAccountUser",
      "roles/container.developer",
      "roles/cloudbuild.workerPoolUser",
      "roles/container.admin"
    ]
  }
}

# Create cloud build triggers
module "image_triggers" {
  source     = "../../../modules/source_repository"
  project_id = var.project_id
  location   = var.region
  triggers   = {
    # developer-tools = {
    #   filename        = "cloudbuild.yaml"
    #   included_files  = null
    #   service_account = module.cb_sa.id
    #   template = {
    #     branch_name = "^master$"
    #     project_id  = var.project_id
    #     repo_name   = "bitbucket_tcinc_iac-developer-tools"
    #     tag_name    = null
    #   }
    #   git_file_source = {
    #     path      = "cloudbuild.yaml"
    #     repo_type = "CLOUD_SOURCE_REPOSITORIES"
    #   }
    #   substitutions = {
    #     _IMAGE = local.image_developer_tools
    #   }
    # }
    atlantis = {
      filename        = "atlantis-vm/cloudbuild.yaml"
      included_files  =  ["atlantis-vm/**", "common/**"]
      service_account = module.cb_sa.id
      description = "Atlantis IaC CI/CD"
      template = {
        branch_name = "^master$"
        project_id  = var.project_id
        repo_name   = "bitbucket_tcinc_kps-images"
        tag_name    = null
      }
      git_file_source = {
        path      = "atlantis-vm/cloudbuild.yaml"
        repo_type = "CLOUD_SOURCE_REPOSITORIES"
      }
      substitutions = {
        _IMAGE = local.image_atlantis_vm
      }
    }
    kube-job = {
      filename        = "kube-job/cloudbuild.yaml"
      included_files  =  ["kube-job/**", "common/**"]
      service_account = module.cb_sa.id
      description     = "Kube job container."
      template = {
        branch_name = "^master$"
        project_id  = var.project_id
        repo_name   = "bitbucket_tcinc_kps-images"
        tag_name    = null
      }
      git_file_source = {
        path      = "kube-job/cloudbuild.yaml"
        repo_type = "CLOUD_SOURCE_REPOSITORIES"
      }
      substitutions = {
        _IMAGE = local.image_kube_job
      }
    }
    vault-pki-exporter-job = {
      filename        = "vault-pki-exporter/cloudbuild.yaml"
      included_files  =  ["vault-pki-exporter/**"]
      service_account = module.cb_sa.id
      description     = "Vault PKI exporter container."
      template = {
        branch_name = "^master$"
        project_id  = var.project_id
        repo_name   = "bitbucket_tcinc_kps-images"
        tag_name    = null
      }
      git_file_source = {
        path      = "vault-pki-exporter/cloudbuild.yaml"
        repo_type = "CLOUD_SOURCE_REPOSITORIES"
      }
      substitutions = {
        _IMAGE = local.image_vault_pki_exporter
      }
    }
    popeye-job = {
      filename        = "popeye/cloudbuild.yaml"
      included_files  =  ["popeye/**"]
      service_account = module.cb_sa.id
      description     = "Popeye CLI container."
      template = {
        branch_name = "^master$"
        project_id  = var.project_id
        repo_name   = "bitbucket_tcinc_kps-images"
        tag_name    = null
      }
      git_file_source = {
        path      = "popeye/cloudbuild.yaml"
        repo_type = "CLOUD_SOURCE_REPOSITORIES"
      }
      substitutions = {
        _IMAGE = local.image_popeye
      }
    }
    helm-builder-job = {
      filename        = "cloud-builder-helm/cloudbuild.yaml"
      included_files  =  ["cloud-builder-helm/**"]
      service_account = module.cb_sa.id
      description     = "Helm Cloud Builder image."
      template = {
        branch_name = "^master$"
        project_id  = var.project_id
        repo_name   = "bitbucket_tcinc_kps-images"
        tag_name    = null
      }
      git_file_source = {
        path      = "cloud-builder-helm/cloudbuild.yaml"
        repo_type = "CLOUD_SOURCE_REPOSITORIES"
      }
      substitutions = {
        _IMAGE = local.image_helm_builder
      }
    }
    command-runner-job = {
      filename        = "kube-command-runner/cloudbuild.yaml"
      included_files  =  ["kube-command-runner/**"]
      service_account = module.cb_sa.id
      description     = "Kube command runner deployment."
      template = {
        branch_name = "^master$"
        project_id  = var.project_id
        repo_name   = "bitbucket_tcinc_kps-images"
        tag_name    = null
      }
      git_file_source = {
        path      = "kube-command-runner/cloudbuild.yaml"
        repo_type = "CLOUD_SOURCE_REPOSITORIES"
      }
      substitutions = {
        _IMAGE = local.image_command_runner
        _CLUSTER_NAME = local.kubert_cluster_name
        _CLUSTER_LOCATION = local.kubert_cluster_zone
        _INGRESS_CLASS_NAME = data.terraform_remote_state.ingress.outputs.ingress_class_name
        _INGRESS_URL = "runner.kubert.tekstackapps.com"
        _CLUSTER_ISSUER = data.terraform_remote_state.certs.outputs.letsencrypt_cluster_issuer_prod
        _NAMESPACE = "kubert-assistant"
        _HELM_BUILDER_IMAGE = local.image_helm_builder
      }
    }
  }
}

# Create private worker pool
resource "google_cloudbuild_worker_pool" "pool" {
  name = "kubert-pool"
  location = local.kubert_cluster_region
  worker_config {
    disk_size_gb = 100
    machine_type = "e2-standard-8"
    no_external_ip = false
  }
  network_config {
    peered_network = data.terraform_remote_state.vpc.outputs.private_pool_peering_vpc_id
    peered_network_ip_range = "/29"
  }
}
