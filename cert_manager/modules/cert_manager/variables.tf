variable "release_name" {
  type        = string
  description = "Release name."
  validation {
    condition     = can(regex("^[a-z]([a-z0-9-]{0,50}[a-z0-9])?$", var.release_name))
    error_message = "The release name must The length must not be longer than 53 characters."
  }
}

variable "repository" {
  type        = string
  description = "Repository URL where to locate the requested chart."
  validation {
    condition     = can(regex("^[a-z]+:\\/\\/([a-z0-9-.]+\\/?)+[a-z0-9]+$", var.repository))
    error_message = "The Repository must follow URL syntax"
  }
}

variable "chart" {
  type        = string
  description = "Chart name to be installed."
}

variable "release_version" {
  type        = string
  description = "Specify the exact chart version to install."
  validation {
    condition     = can(regex("^([0-9]+\\.)+[0-9]+$", var.release_version))
    error_message = "The version number must be only numbers and dots to split major from minor version. i.e. 1.2.34"
  }
}

variable "namespace" {
  type = string
  description = "The namespace to install the release into."
}

variable "values" {
  type = list(string)
  description = "List of values in raw yaml to pass to helm. Values will be merged, in order, as Helm does with multiple -f options."
}

variable "acme_url_server" {
  type = string
  description = "ACME URL server, where the certificates are generated and signed (if apply)."
  validation {
    condition = can(regex("^https://acme-(staging-)?v02.api.letsencrypt.org/directory$", var.acme_url_server))
    error_message = "URL is not valid. Only accept https://acme-staging-v02.api.letsencrypt.org/directory (staging environment) or https://acme-v02.api.letsencrypt.org/directory (prod environment)."
  }
}

variable "cluster_issuer_name" {
  type = string
  description = "Name of ClusterIssuer."
}

variable "self_signed_cluster_issuer_name" {
  type = string
  description = "Name of Self-signed ClusterIssuer."
}