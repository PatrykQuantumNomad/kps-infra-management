/**
 * Security policy for Atlantis Compute VM.
 *
 * Copyright 2023 Translucent Computing Inc.
 */

locals {
  ip4_ranges_groups = chunklist(var.bitbucket_ip_ranges_ip4, 5)
  ip6_ranges_groups = chunklist(var.bitbucket_ip_ranges_ip6, 5)
}

resource "google_compute_security_policy" "atlantis_policy" {
  count       = var.enforce_security_policy ? 1 : 0
  name        = var.glb_security_policy_name
  description = "Policy blocking all traffic except from Bitbucket Webhooks and Only traffic from US/CA."
  project     = var.project_id
  type        = "CLOUD_ARMOR"

  adaptive_protection_config {
    layer_7_ddos_defense_config {
      enable = true
    }
  }

  rule {
    # Allow from request from CA and US
    action      = "allow"
    priority    = "1"
    description = "Rule: Allow CA and US"
    match {
      expr {
        expression = "origin.region_code.matches('^CA|US$')"
      }
    }
  }

  dynamic "rule" {
    for_each = local.ip4_ranges_groups
    content {
      action      = "allow"
      priority    = 100 + rule.key
      description = "Rule: Allow bitbucket hooks, IP4 group ${rule.key}"
      match {
        expr {
          expression = join(" || ", [for ip in rule.value : "inIpRange(origin.ip, '${ip}')"])
        }
      }
    }
  }

  dynamic "rule" {
    for_each = local.ip6_ranges_groups
    content {
      action      = "allow"
      priority    = 200 + rule.key
      description = "Rule: Allow bitbucket hooks, IP6 group ${rule.key}"
      match {
        expr {
          expression = join(" || ", [for ip in rule.value : "inIpRange(origin.ip, '${ip}')"])
        }
      }
    }
  }

  rule {
    # Log4j vulnerability
    action      = "deny(403)"
    priority    = "300"
    description = "CVE-2021-44228 (https://nvd.nist.gov/vuln/detail/CVE-2021-44228)"
    match {
      expr {
        expression = "evaluatePreconfiguredExpr('cve-canary')"
      }
    }
  }

  rule {
    action   = "rate_based_ban"
    priority = "301"
    match {
      versioned_expr = "SRC_IPS_V1"
      config {
        src_ip_ranges = ["*"]
      }
    }
    rate_limit_options {
      conform_action   = "allow"
      exceed_action    = "deny(429)"
      ban_duration_sec = 120
      rate_limit_threshold {
        count        = 100
        interval_sec = 60
      }
    }
  }

  rule {
    # Deny all by default
    action      = "deny(403)"
    priority    = "2147483647"
    description = "Default rule: deny all"

    match {
      versioned_expr = "SRC_IPS_V1"
      config {
        src_ip_ranges = ["*"]
      }
    }
  }

}

resource "google_compute_security_policy" "atlantis_policy_iap" {
  count       = var.enforce_security_policy ? 1 : 0
  name        = var.glb_security_policy_name_iap
  description = "Policy blocking all traffic except from example range"
  project     = var.project_id
  type        = "CLOUD_ARMOR"

  adaptive_protection_config {
    layer_7_ddos_defense_config {
      enable = true
    }
  }

  rule {
    # Allow from request from CA and US
    action      = "allow"
    priority    = "1"
    description = "Rule: Allow CA and US"
    match {
      expr {
        expression = "origin.region_code.matches('^CA|US$')"
      }
    }
  }

  rule {
    action   = "allow"
    priority = "2147483647"
    description = "default rule"
    match {
      versioned_expr = "SRC_IPS_V1"
      config {
        src_ip_ranges = ["*"]
      }
    }
  }
}
