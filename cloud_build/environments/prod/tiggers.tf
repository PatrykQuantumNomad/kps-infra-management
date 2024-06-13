/**
 * Trigger for Cloud Build.
 *
 * Copyright 2024 Translucent Computing Inc.
 */

locals {
  triggers = {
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
        branch_name = "^main$"
        project_id  = var.project_id
        repo_name   = "bitbucket_tcinc_kps-assistant"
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
        _CLUSTER_ISSUER = data.terraform_remote_state.certs.outputs.letsencrypt_cluster_issuer_prod
        _HELM_BUILDER_IMAGE = local.image_helm_builder
        _HELM_REPO = data.terraform_remote_state.helm_repo.outputs.image_path
        _PROM_LABEL_KEY = data.terraform_remote_state.prom_stack.outputs.prometheus_selector_key
        _PROM_LABEL_VALUE = data.terraform_remote_state.prom_stack.outputs.prometheus_selector_value
      }
    }
    lobechat-plugin-command-runner-job = {
      filename        = "lobe-chat-plugin-command-runner/cloudbuild.yaml"
      included_files  =  ["lobe-chat-plugin-command-runner/**"]
      service_account = module.cb_sa.id
      description     = "Lobechat Plugin command runner deployment."
      template = {
        branch_name = "^main$"
        project_id  = var.project_id
        repo_name   = "bitbucket_tcinc_kps-assistant"
        tag_name    = null
      }
      git_file_source = {
        path      = "lobe-chat-plugin-command-runner/cloudbuild.yaml"
        repo_type = "CLOUD_SOURCE_REPOSITORIES"
      }
      substitutions = {
        _IMAGE = local.image_lobechat_command_runner
        _CLUSTER_NAME = local.kubert_cluster_name
        _CLUSTER_LOCATION = local.kubert_cluster_zone
        _INGRESS_CLASS_NAME = data.terraform_remote_state.ingress.outputs.ingress_class_name
        _CLUSTER_ISSUER = data.terraform_remote_state.certs.outputs.letsencrypt_cluster_issuer_prod
        _HELM_BUILDER_IMAGE = local.image_helm_builder
        _HELM_REPO = data.terraform_remote_state.helm_repo.outputs.image_path
        _PROM_LABEL_KEY = data.terraform_remote_state.prom_stack.outputs.prometheus_selector_key
        _PROM_LABEL_VALUE = data.terraform_remote_state.prom_stack.outputs.prometheus_selector_value
      }
    }
    lobechat-job = {
      filename        = "cloudbuild.yaml"
      included_files  =  []
      service_account = module.cb_sa.id
      description     = "Lobe-chat deployment."
      template = {
        branch_name = "^main$"
        project_id  = var.project_id
        repo_name   = "bitbucket_tcinc_kps-lobe-chat"
        tag_name    = null
      }
      git_file_source = {
        path      = "cloudbuild.yaml"
        repo_type = "CLOUD_SOURCE_REPOSITORIES"
      }
      substitutions = {
        _IMAGE = local.image_lobechat
        _CLUSTER_NAME = local.kubert_cluster_name
        _CLUSTER_LOCATION = local.kubert_cluster_zone
        _INGRESS_CLASS_NAME = data.terraform_remote_state.ingress.outputs.ingress_class_name
        _CLUSTER_ISSUER = data.terraform_remote_state.certs.outputs.letsencrypt_cluster_issuer_prod
        _HELM_BUILDER_IMAGE = local.image_helm_builder
        _HELM_REPO = data.terraform_remote_state.helm_repo.outputs.image_path
        _PROM_LABEL_KEY = data.terraform_remote_state.prom_stack.outputs.prometheus_selector_key
        _PROM_LABEL_VALUE = data.terraform_remote_state.prom_stack.outputs.prometheus_selector_value
        _LOBE_CHAT_SECRET = data.terraform_remote_state.es_man.outputs.lobchat_secret_name
        _KEYCLOAK_DOMAIN = data.terraform_remote_state.kc.outputs.keycloak_domain
        _KEYCLOAK_OPS_REALM = data.terraform_remote_state.kc_man.outputs.keycloak_ops_realm
      }
    }
    lobechat-plugin-repo-job = {
      filename        = "lobe-chat-plugin-repo/cloudbuild.yaml"
      included_files  =  ["lobe-chat-plugin-repo/**"]
      service_account = module.cb_sa.id
      description     = "Lobechat Plugin repo deployment."
      template = {
        branch_name = "^main$"
        project_id  = var.project_id
        repo_name   = "bitbucket_tcinc_kps-assistant"
        tag_name    = null
      }
      git_file_source = {
        path      = "lobe-chat-plugin-repo/cloudbuild.yaml"
        repo_type = "CLOUD_SOURCE_REPOSITORIES"
      }
      substitutions = {
        _CLUSTER_NAME = local.kubert_cluster_name
        _CLUSTER_LOCATION = local.kubert_cluster_zone
        _INGRESS_CLASS_NAME = data.terraform_remote_state.ingress.outputs.ingress_class_name
        _CLUSTER_ISSUER = data.terraform_remote_state.certs.outputs.letsencrypt_cluster_issuer_prod
        _HELM_BUILDER_IMAGE = local.image_helm_builder
        _HELM_REPO = data.terraform_remote_state.helm_repo.outputs.image_path
      }
    }
    lobechat-agent-repo-job = {
      filename        = "lobe-chat-agent-repo/cloudbuild.yaml"
      included_files  =  ["lobe-chat-agent-repo/**"]
      service_account = module.cb_sa.id
      description     = "Lobechat Agent repo deployment."
      template = {
        branch_name = "^main$"
        project_id  = var.project_id
        repo_name   = "bitbucket_tcinc_kps-assistant"
        tag_name    = null
      }
      git_file_source = {
        path      = "lobe-chat-agent-repo/cloudbuild.yaml"
        repo_type = "CLOUD_SOURCE_REPOSITORIES"
      }
      substitutions = {
        _CLUSTER_NAME = local.kubert_cluster_name
        _CLUSTER_LOCATION = local.kubert_cluster_zone
        _INGRESS_CLASS_NAME = data.terraform_remote_state.ingress.outputs.ingress_class_name
        _CLUSTER_ISSUER = data.terraform_remote_state.certs.outputs.letsencrypt_cluster_issuer_prod
        _HELM_BUILDER_IMAGE = local.image_helm_builder
        _HELM_REPO = data.terraform_remote_state.helm_repo.outputs.image_path
      }
    }
    keycloak-theme-job = {
      filename        = "keycloak-theme/cloudbuild.yaml"
      included_files  =  ["keycloak-theme/**"]
      service_account = module.cb_sa.id
      description     = "keycloak theme container."
      template = {
        branch_name = "^master$"
        project_id  = var.project_id
        repo_name   = "bitbucket_tcinc_kps-images"
        tag_name    = null
      }
      git_file_source = {
        path      = "keycloak-theme/cloudbuild.yaml"
        repo_type = "CLOUD_SOURCE_REPOSITORIES"
      }
      substitutions = {
        _IMAGE = local.image_keycloak_theme
      }
    }
  }
}
