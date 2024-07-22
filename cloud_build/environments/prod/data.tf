/**
 * Data resources for Cloud Build.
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

# Retrieve public artifact registry from TF state
data "terraform_remote_state" "artifact_registry_public" {
  backend = "gcs"
  config = {
    bucket = var.data_ar_public_bucket
    prefix = var.data_ar_public_bucket_prefix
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

# Retrieve Helm repo from TF state
data "terraform_remote_state" "helm_repo" {
  backend = "gcs"
  config = {
    bucket = var.data_helm_repo_bucket
    prefix = var.data_helm_repo_bucket_prefix
  }
}

# Retrieve Prom stack from TF state
data "terraform_remote_state" "prom_stack" {
  backend = "gcs"
  config = {
    bucket = var.data_prom_stack_bucket
    prefix = var.data_prom_stack_bucket_prefix
  }
}

# Retrieve external secrets management from TF state
data "terraform_remote_state" "es_man" {
  backend = "gcs"
  config = {
    bucket = var.data_es_man_bucket
    prefix = var.data_es_man_bucket_prefix
  }
}


#Retrieve Keycloak management from TF state
data "terraform_remote_state" "kc_man" {
  backend = "gcs"
  config = {
    bucket = var.data_kc_man_bucket
    prefix = var.data_kc_man_bucket_prefix
  }
}

#Retrieve Keycloak from TF state
data "terraform_remote_state" "kc" {
  backend = "gcs"
  config = {
    bucket = var.data_kc_bucket
    prefix = var.data_kc_bucket_prefix
  }
}

#Retrieve Bastion Host from TF state
data "terraform_remote_state" "bastion" {
  backend = "gcs"
  config = {
    bucket = var.data_bastion_bucket
    prefix = var.data_bastion_bucket_prefix
  }
}

#Retrieve SQL Server for Assistant from TF state
data "terraform_remote_state" "sql_server_assistant" {
  backend = "gcs"
  config = {
    bucket = var.data_sql_server_assistant_bucket
    prefix = var.data_sql_server_assistant_bucket_prefix
  }
}
