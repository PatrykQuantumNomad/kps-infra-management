/**
 * Trigger for Cloud Build.
 *
 * Copyright 2024 Translucent Computing Inc.
 */

locals {
   # Image names
  image_developer_tools         = "${data.terraform_remote_state.artifact_registry.outputs.image_path}/developer-tools"
  image_atlantis_vm             = "${data.terraform_remote_state.artifact_registry.outputs.image_path}/atlantis-vm"
  image_kube_job                = "${data.terraform_remote_state.artifact_registry.outputs.image_path}/kube-job"
  image_vault_pki_exporter      = "${data.terraform_remote_state.artifact_registry.outputs.image_path}/vault-pki-exporter"
  image_popeye                  = "${data.terraform_remote_state.artifact_registry.outputs.image_path}/popeye"
  image_helm_builder            = "${data.terraform_remote_state.artifact_registry.outputs.image_path}/helm-builder"

  image_command_runner          = "${data.terraform_remote_state.artifact_registry.outputs.image_path}/command-runner"
  image_command_runner_public   = "${data.terraform_remote_state.artifact_registry_public.outputs.image_path}/command-runner"

  image_sql_command_runner      = "${data.terraform_remote_state.artifact_registry.outputs.image_path}/mssql-command-runner"

  image_lobechat_command_runner        = "${data.terraform_remote_state.artifact_registry.outputs.image_path}/lobechat-plugin-command-runner"
  image_lobechat_command_runner_public = "${data.terraform_remote_state.artifact_registry_public.outputs.image_path}/plugin-gateway"

  image_lobechat                = "${data.terraform_remote_state.artifact_registry.outputs.image_path}/lobechat"
  image_lobechat_public         = "${data.terraform_remote_state.artifact_registry_public.outputs.image_path}/lobechat"

  image_lobechat_plugin_repo        = "${data.terraform_remote_state.artifact_registry.outputs.image_path}/lobechat-plugin-repo"
  image_lobechat_plugin_repo_public = "${data.terraform_remote_state.artifact_registry_public.outputs.image_path}/plugin-repo"

  image_lobechat_agent_repo        = "${data.terraform_remote_state.artifact_registry.outputs.image_path}/lobechat-agent-repo"
  image_lobechat_agent_repo_public = "${data.terraform_remote_state.artifact_registry_public.outputs.image_path}/agent-repo"

  image_keycloak_theme          = "${data.terraform_remote_state.artifact_registry.outputs.image_path}/keycloak-theme"

  cloud_build_ssh_key_secret_name = data.terraform_remote_state.bastion.outputs.cloud_build_ssh_key_secret_name

  # LangFlow config
  langflow_frontend_image = "${data.terraform_remote_state.artifact_registry.outputs.image_path}/langflow-frontend"
  langflow_backend_image  = "${data.terraform_remote_state.artifact_registry.outputs.image_path}/langflow-backend"
  langflow_frontend_uid   = 10000
  langflow_backend_uid    = 10000
  langflow_frontend_gid   = 10000
  langflow_backend_gid    = 10000

  triggers = {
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
        _SSH_KEY_SECRET_NAME = local.cloud_build_ssh_key_secret_name
        _IMAGE = local.image_command_runner
        _IMAGE_PUBLIC = local.image_command_runner_public
        _CLUSTER_NAME = local.kubert_cluster_name
        _CLUSTER_LOCATION = local.kubert_cluster_zone
        _HELM_BUILDER_IMAGE = local.image_helm_builder
        _HELM_REPO = data.terraform_remote_state.helm_repo.outputs.image_path
        _PROM_LABEL_KEY = data.terraform_remote_state.prom_stack.outputs.prometheus_selector_key
        _PROM_LABEL_VALUE = data.terraform_remote_state.prom_stack.outputs.prometheus_selector_value
        _BASTION_HOST_NAME = data.terraform_remote_state.bastion.outputs.bastion_name
        _BASTION_HOST_ZONE = data.terraform_remote_state.bastion.outputs.bastion_zone
        _KEYCLOAK_DOMAIN = data.terraform_remote_state.kc.outputs.keycloak_domain
        _KEYCLOAK_OPS_REALM = data.terraform_remote_state.kc_man.outputs.keycloak_ops_realm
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
        _SSH_KEY_SECRET_NAME = local.cloud_build_ssh_key_secret_name
        _IMAGE = local.image_lobechat_command_runner
        _IMAGE_PUBLIC = local.image_lobechat_command_runner_public
        _CLUSTER_NAME = local.kubert_cluster_name
        _CLUSTER_LOCATION = local.kubert_cluster_zone
        _INGRESS_CLASS_NAME = data.terraform_remote_state.ingress.outputs.ingress_class_name
        _CLUSTER_ISSUER = data.terraform_remote_state.certs.outputs.letsencrypt_cluster_issuer_prod
        _HELM_BUILDER_IMAGE = local.image_helm_builder
        _HELM_REPO = data.terraform_remote_state.helm_repo.outputs.image_path
        _PROM_LABEL_KEY = data.terraform_remote_state.prom_stack.outputs.prometheus_selector_key
        _PROM_LABEL_VALUE = data.terraform_remote_state.prom_stack.outputs.prometheus_selector_value
        _BASTION_HOST_NAME = data.terraform_remote_state.bastion.outputs.bastion_name
        _BASTION_HOST_ZONE = data.terraform_remote_state.bastion.outputs.bastion_zone
        _KEYCLOAK_DOMAIN = data.terraform_remote_state.kc.outputs.keycloak_domain
        _KEYCLOAK_OPS_REALM = data.terraform_remote_state.kc_man.outputs.keycloak_ops_realm
        _LOBE_CHAT_SECRET = data.terraform_remote_state.es_man.outputs.lobechat_secret_name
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
        _SSH_KEY_SECRET_NAME = local.cloud_build_ssh_key_secret_name
        _IMAGE = local.image_lobechat
        _IMAGE_PUBLIC = local.image_lobechat_public
        _CLUSTER_NAME = local.kubert_cluster_name
        _CLUSTER_LOCATION = local.kubert_cluster_zone
        _INGRESS_CLASS_NAME = data.terraform_remote_state.ingress.outputs.ingress_class_name
        _CLUSTER_ISSUER = data.terraform_remote_state.certs.outputs.letsencrypt_cluster_issuer_prod
        _HELM_BUILDER_IMAGE = local.image_helm_builder
        _HELM_REPO = data.terraform_remote_state.helm_repo.outputs.image_path
        _PROM_LABEL_KEY = data.terraform_remote_state.prom_stack.outputs.prometheus_selector_key
        _PROM_LABEL_VALUE = data.terraform_remote_state.prom_stack.outputs.prometheus_selector_value
        _LOBE_CHAT_SECRET = data.terraform_remote_state.es_man.outputs.lobechat_secret_name
        _KEYCLOAK_DOMAIN = data.terraform_remote_state.kc.outputs.keycloak_domain
        _KEYCLOAK_OPS_REALM = data.terraform_remote_state.kc_man.outputs.keycloak_ops_realm
        _BASTION_HOST_NAME = data.terraform_remote_state.bastion.outputs.bastion_name
        _BASTION_HOST_ZONE = data.terraform_remote_state.bastion.outputs.bastion_zone
      }
    }
    lobechat-plugin-repo-job = {
      filename        = "lobe-chat-plugin-repo/cloudbuild.yaml"
      included_files  =  ["lobe-chat-plugin-repo/**"]
      service_account = module.cb_sa.id
      description     = "Lobe chat Plugin repo deployment."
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
        _SSH_KEY_SECRET_NAME = local.cloud_build_ssh_key_secret_name
        _IMAGE = local.image_lobechat_plugin_repo
        _IMAGE_PUBLIC = local.image_lobechat_plugin_repo_public
        _CLUSTER_NAME = local.kubert_cluster_name
        _CLUSTER_LOCATION = local.kubert_cluster_zone
        _INGRESS_CLASS_NAME = data.terraform_remote_state.ingress.outputs.ingress_class_name
        _CLUSTER_ISSUER = data.terraform_remote_state.certs.outputs.letsencrypt_cluster_issuer_prod
        _HELM_BUILDER_IMAGE = local.image_helm_builder
        _HELM_REPO = data.terraform_remote_state.helm_repo.outputs.image_path
        _BASTION_HOST_NAME = data.terraform_remote_state.bastion.outputs.bastion_name
        _BASTION_HOST_ZONE = data.terraform_remote_state.bastion.outputs.bastion_zone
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
        _SSH_KEY_SECRET_NAME = local.cloud_build_ssh_key_secret_name
        _IMAGE = local.image_lobechat_agent_repo
        _IMAGE_PUBLIC = local.image_lobechat_agent_repo_public
        _CLUSTER_NAME = local.kubert_cluster_name
        _CLUSTER_LOCATION = local.kubert_cluster_zone
        _INGRESS_CLASS_NAME = data.terraform_remote_state.ingress.outputs.ingress_class_name
        _CLUSTER_ISSUER = data.terraform_remote_state.certs.outputs.letsencrypt_cluster_issuer_prod
        _HELM_BUILDER_IMAGE = local.image_helm_builder
        _HELM_REPO = data.terraform_remote_state.helm_repo.outputs.image_path
        _BASTION_HOST_NAME = data.terraform_remote_state.bastion.outputs.bastion_name
        _BASTION_HOST_ZONE = data.terraform_remote_state.bastion.outputs.bastion_zone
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
    sql-server-data-import = {
      filename        = "sql-server-import/cloudbuild.yaml"
      included_files  =  ["sql-server-import/**"]
      service_account = module.cb_sa.id
      description     = "Data import for SQL Server Assistant."
      template = {
        branch_name = "^master$"
        project_id  = var.project_id
        repo_name   = "bitbucket_tcinc_kps-images"
        tag_name    = null
      }
      git_file_source = {
        path      = "sql-server-import/cloudbuild.yaml"
        repo_type = "CLOUD_SOURCE_REPOSITORIES"
      }
      substitutions = {
        _DATABASE_PASSWORD_KEY = data.terraform_remote_state.sql_server_assistant.outputs.sql_server_root_password_secret_name
        _IMPORT_DATABASE_NAME = data.terraform_remote_state.sql_server_assistant.outputs.database_name
        _IMPORT_DATABASE_INSTANCE_NAME = data.terraform_remote_state.sql_server_assistant.outputs.instance_name
        _IMPORT_DATABASE_INSTANCE_PROJECT = data.terraform_remote_state.sql_server_assistant.outputs.instance_project
        _IMPORT_DATABASE_INSTANCE_REGION = data.terraform_remote_state.sql_server_assistant.outputs.instance_region
        _IMPORT_USERNAME = data.terraform_remote_state.sql_server_assistant.outputs.sql_server_username
      }
    }
    mssql-command-runner-job = {
      filename        = "sql-server-runner/cloudbuild.yaml"
      included_files  =  ["sql-server-runner/**"]
      service_account = module.cb_sa.id
      description     = "Kubert MS SQL command runner deployment."
      template = {
        branch_name = "^main$"
        project_id  = var.project_id
        repo_name   = "bitbucket_tcinc_kps-assistant"
        tag_name    = null
      }
      git_file_source = {
        path      = "sql-server-runner/cloudbuild.yaml"
        repo_type = "CLOUD_SOURCE_REPOSITORIES"
      }
      substitutions = {
        _SSH_KEY_SECRET_NAME = local.cloud_build_ssh_key_secret_name
        _IMAGE = local.image_sql_command_runner
        _CLUSTER_NAME = local.kubert_cluster_name
        _CLUSTER_LOCATION = local.kubert_cluster_zone
        _HELM_BUILDER_IMAGE = local.image_helm_builder
        _HELM_REPO = data.terraform_remote_state.helm_repo.outputs.image_path
        _PROM_LABEL_KEY = data.terraform_remote_state.prom_stack.outputs.prometheus_selector_key
        _PROM_LABEL_VALUE = data.terraform_remote_state.prom_stack.outputs.prometheus_selector_value
        _BASTION_HOST_NAME = data.terraform_remote_state.bastion.outputs.bastion_name
        _BASTION_HOST_ZONE = data.terraform_remote_state.bastion.outputs.bastion_zone
        _LOBE_CHAT_SECRET = data.terraform_remote_state.es_man.outputs.lobechat_secret_name
        _IMPORT_DATABASE_NAME = data.terraform_remote_state.sql_server_assistant.outputs.database_name
        _IMPORT_DATABASE_INSTANCE_NAME = data.terraform_remote_state.sql_server_assistant.outputs.instance_name
        _IMPORT_DATABASE_INSTANCE_PROJECT = data.terraform_remote_state.sql_server_assistant.outputs.instance_project
        _IMPORT_DATABASE_INSTANCE_REGION = data.terraform_remote_state.sql_server_assistant.outputs.instance_region
        _DATABASE_SECRET = data.terraform_remote_state.sql_server_assistant.outputs.sgl_server_kubernetes_secret_name
        _EXPORT_BUCKET = data.terraform_remote_state.sql_server_assistant.outputs.kubert_assistant_mssql_agent_bucket_name
      }
    }
    langflow-job = {
      filename        = "cloudbuild.yaml"
      included_files  =  []
      service_account = module.cb_sa.id
      description = "LangFlow IaC CI/CD"
      template = {
        branch_name = "^main$"
        project_id  = var.project_id
        repo_name   = "bitbucket_tcinc_kubert-langflow"
        tag_name    = null
      }
      git_file_source = {
        path      = "cloudbuild.yaml"
        repo_type = "CLOUD_SOURCE_REPOSITORIES"
      }
      substitutions = {
        _IMAGE_FRONTEND = local.langflow_frontend_image
        _IMAGE_BACKEND  = local.langflow_backend_image
        _FRONTEND_UID   = local.langflow_frontend_uid
        _FRONTEND_GID   = local.langflow_frontend_gid
        _BACKEND_UID    = local.langflow_backend_uid
        _BACKEND_GID    = local.langflow_backend_gid
      }
    }
  }
}
