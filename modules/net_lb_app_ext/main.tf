/**
 * Main resources for LB App Ext module.
 *
 * Copyright 2023 Translucent Computing Inc.
 */


locals {
  fwd_rule_ports = (
    var.protocol == "HTTPS" ? [443] : coalesce(var.ports, [80])
  )
  fwd_rule_target = (
    var.protocol == "HTTPS"
    ? google_compute_target_https_proxy.default.0.id
    : google_compute_target_http_proxy.default.0.id
  )
  proxy_ssl_certificates = concat(
    coalesce(var.ssl_certificates.certificate_ids, []),
    [for k, v in google_compute_ssl_certificate.default : v.id],
    [for k, v in google_compute_managed_ssl_certificate.default : v.id]
  )
}

resource "google_compute_global_forwarding_rule" "default" {
  provider    = google-beta
  project     = var.project_id
  name        = var.name
  description = var.description
  ip_address  = var.address
  ip_protocol = "TCP"
  load_balancing_scheme = (
    var.use_classic_version ? "EXTERNAL" : "EXTERNAL_MANAGED"
  )
  port_range = join(",", local.fwd_rule_ports)
  labels     = var.labels
  target     = local.fwd_rule_target
}

# certificates

resource "google_compute_ssl_certificate" "default" {
  for_each    = var.ssl_certificates.create_configs
  project     = var.project_id
  name        = "${var.name}-${each.key}"
  certificate = trimspace(each.value.certificate)
  private_key = trimspace(each.value.private_key)
  lifecycle {
    create_before_destroy = true
  }
}

resource "google_compute_managed_ssl_certificate" "default" {
  for_each    = var.ssl_certificates.managed_configs
  project     = var.project_id
  name        = "${var.name}-${each.key}"
  description = each.value.description
  managed {
    domains = each.value.domains
  }
  lifecycle {
    create_before_destroy = true
  }
}

# proxies

resource "google_compute_target_http_proxy" "default" {
  count       = var.protocol == "HTTPS" ? 0 : 1
  project     = var.project_id
  name        = var.name
  description = var.description
  url_map     = google_compute_url_map.default.id
}

resource "google_compute_target_https_proxy" "default" {
  count            = var.protocol == "HTTPS" ? 1 : 0
  project          = var.project_id
  name             = var.name
  description      = var.description
  certificate_map  = var.https_proxy_config.certificate_map
  quic_override    = var.https_proxy_config.quic_override
  ssl_certificates = local.proxy_ssl_certificates
  ssl_policy       = var.https_proxy_config.ssl_policy
  url_map          = google_compute_url_map.default.id
}
