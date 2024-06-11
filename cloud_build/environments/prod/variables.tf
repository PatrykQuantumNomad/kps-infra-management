/**
 * Variables for cloud build
 *
 * Copyright 2023 Translucent Computing Inc.
 */

variable "project_id" {
  description = "Google Cloud project ID to used to created the Cloud Build triggers."
  type        = string
}

variable "region" {
  description = "The Cloud Build region for the trigger."
  type        = string
}

variable "data_ar_bucket" {
  description = "The GCS bucket where the Artifact Registry configuration is stored."
  type        = string
}

variable "data_ar_bucket_prefix" {
  description = "The GCS bucket prefix where the Artifact Registry configuration is stored."
  type        = string
}

variable "data_ingress_bucket" {
  description = "The GCS bucket where the Ingress configuration is stored."
  type        = string
}

variable "data_ingress_bucket_prefix" {
  description = "The GCS bucket prefix where the Ingress configuration is stored."
  type        = string
}

variable "data_certs_bucket" {
  description = "The GCS bucket where the Certs configuration is stored."
  type        = string
}

variable "data_certs_bucket_prefix" {
  description = "The GCS bucket prefix where the Certs configuration is stored."
  type        = string
}

variable "data_vpc_bucket" {
  description = "The GCS bucket where the VPC configuration is stored."
  type        = string
}

variable "data_vpc_bucket_prefix" {
  description = "The GCS bucket prefix where the VPC configuration is stored."
  type        = string
}

variable "data_helm_repo_bucket" {
  description = "The GCS bucket where the Helm repo configuration is stored."
  type        = string
}

variable "data_helm_repo_bucket_prefix" {
  description = "The GCS bucket prefix where the Helm repo configuration is stored."
  type        = string
}

variable "data_prom_stack_bucket" {
  description = "TF state GCS bucket for Prom Stack deployment."
  type        = string
}

variable "data_prom_stack_bucket_prefix" {
  description = "Folder for the GCS bucket for Prom Stack deployment."
  type        = string
}

variable "data_es_man_bucket" {
  description = "TF state GCS bucket for external secrets management"
  type        = string
}

variable "data_es_man_bucket_prefix" {
  description = "Folder for the GCS bucket for external secrets management"
  type        = string
}

variable "data_kc_man_bucket" {
  description = "TF state GCS bucket for Keycloak management"
  type        = string
}

variable "data_kc_man_bucket_prefix" {
  description = "Folder for the GCS bucket for Keycloak management"
  type        = string
}

variable "data_kc_bucket" {
  description = "TF state GCS bucket for Keycloak"
  type        = string
}

variable "data_kc_bucket_prefix" {
  description = "Folder for the GCS bucket for Keycloak"
  type        = string
}
