/**
 * Security policy for Atlantis Compute VM.
 *
 * Copyright 2023 Translucent Computing Inc.
 */


resource "google_compute_security_policy" "atlantis_policy" {
  count   = var.enforce_security_policy ? 1 : 0
  name    = var.glb_security_policy_name
  project = var.project_id
  type = "CLOUD_ARMOR"

  adaptive_protection_config {
    layer_7_ddos_defense_config {
      enable = true
    }
  }

  rule {
    action   = "rate_based_ban"
    priority = "100"
    match {
      versioned_expr = "SRC_IPS_V1"
      config {
        src_ip_ranges = ["*"]
      }
    }
    rate_limit_options {
      conform_action   = "allow"
      exceed_action    = "deny(429)"
      ban_duration_sec = 60
      rate_limit_threshold {
        count        = 600
        interval_sec = 300
      }
    }
  }

  rule {
    action   = "allow"
    priority = "2147483647"
    match {
      versioned_expr = "SRC_IPS_V1"
      config {
        src_ip_ranges = ["*"]
      }
    }
    description = "default rule"
  }

}
