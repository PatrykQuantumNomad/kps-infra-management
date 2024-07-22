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

variable "data_ar_public_bucket" {
  description = "The GCS bucket where the public Artifact Registry configuration is stored."
  type        = string
}

variable "data_ar_public_bucket_prefix" {
  description = "The GCS bucket prefix where the public Artifact Registry configuration is stored."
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

variable "data_bastion_bucket" {
  description = "The GCS bucket where the Bastion Host state."
  type        = string
}

variable "data_bastion_bucket_prefix" {
  description = "The GCS bucket prefix where the Bastion Host state folder."
  type        = string
}

variable "data_sql_server_assistant_bucket" {
  description = "The GCS bucket where the Cloud SQL SQL Server state is."
  type        = string
}

variable "data_sql_server_assistant_bucket_prefix" {
  description = "The GCS bucket prefix where the Cloud SQL SQL Server state folder is."
  type        = string
}


variable "wp_machine_type" {
  description = "The machine type for the worker pool"
  type        = string
}

variable "wp_disk_size" {
  default = "100"
  type = number
}

variable "wp_name" {
  description = "The name of the worker pool"
  type        = string
}

variable "address_type" {
  type = string
  default = "INTERNAL"
}
variable "purpose" {
  type = string
  default = "VPC_PEERING"
}

variable "allocation_prefix_length" {
  description = "Prefix length to be determined in the in the VPC Private Service IP Allocation"
  type = string
}

variable "cb_prefix_length" {
  description = "The prefix length used for Cloud Build within the worker pool."
  type = string
}

variable "alloc_range_address" {
  description = "IP Address Range to be determined in the in the VPC Private Service IP Allocation"
  type = string
}

variable "wp_range_name" {
  description = "IP Range for the Private Access Connection for the Cloud Build reservation"
  type = string
}

variable "reserved_peering_ranges" {
  description = "Reserved IP Allocated ranges for the NewtworkingServicesConnection API. This must include the workerpool_range name and other ranges that already exists in the existing connection"
  type = list(string)
}

variable "peering_import_custom_routes" {
  type = bool
  description = "Set this value True if you want to import the custom routes from the VPC to the Service Provider Network"
}

variable "peering_export_custom_routes" {
  type = bool
  description = "Set this value True if you want to export the custom routes from the VPC to the Service Provider Network"
}
