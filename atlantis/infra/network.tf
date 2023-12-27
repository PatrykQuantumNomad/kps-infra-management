/**
 * Network resources for Atlantis Compute VM deployment.
 *
 * Copyright 2023 Translucent Computing Inc.
 */


# Create firewall rule for health checks
module "firewall" {
  source     = "../../../../../../modules/net_vpc_firewall"
  project_id = var.project_id
  network    = data.terraform_remote_state.vpc.outputs.vpc_id
  default_rules_config = {
    disabled = true
  }
  ingress_rules = {
    allow-ingress-helth-checks = {
      description        = "Allow ingress for health checks to Atlantis VM."
      source_ranges      = distinct(concat(
        data.google_netblock_ip_ranges.this["health-checkers"].cidr_blocks_ipv4,
        data.google_netblock_ip_ranges.this["legacy-health-checkers"].cidr_blocks_ipv4,
      ))
      targets = local.atlantis_network_traffic_tags
    }
  }
}

# Create Global Load blancer and associted networking assets
module "glb" {
  source     = "../../../../../../modules/net_lb_app_ext"
  name       = "tc-tekstack-kps-${var.environment}-atlantis-lb"
  project_id = var.project_id
  use_classic_version = false
  address = data.terraform_remote_state.vpc.outputs.atlantis_ip.id
  backend_service_configs = {
    default = {
      description = "Atlantis VM backend service."
      backends = [
        {
          backend         = module.mig.group_manager.instance_group
          balancing_mode  =  "UTILIZATION"
          max_utilization = 0.8
        }
      ]
      enable_cdn                      = false
      connection_draining_timeout_sec = 5
      protocol                        = "HTTP"
      port_name                       = var.instance_group_port_name
      log_sample_rate                 = 1
      session_affinity                = "NONE"
      timeout_sec                     = 180
      security_policy                 = try(google_compute_security_policy.atlantis_policy[0].name, null)
    }
    iap = {
      description = "Atlantis VM IAP backend service."
      backends = [
        {
          backend         = module.mig.group_manager.instance_group
          balancing_mode  =  "UTILIZATION"
          max_utilization = 0.8
        }
      ]
      iap_config = try({
        oauth2_client_id     = google_iap_client.iap_client.client_id,
        oauth2_client_secret = google_iap_client.iap_client.secret
      }, null)
      enable_cdn                      = false
      connection_draining_timeout_sec = 5
      protocol                        = "HTTP"
      port_name                       = var.instance_group_port_name
      log_sample_rate                 = 1
      session_affinity                = "NONE"
      timeout_sec                     = 180
      security_policy                 = try(google_compute_security_policy.atlantis_policy_iap[0].name, null)
    }
  }
  health_check_configs = {
    default = {
      description         = "Atlantis VM Health check via http."
      check_interval_sec  = var.glb_hc_interval
      timeout_sec         = var.glb_hc_timeout
      unhealthy_threshold = var.glb_hc_unhealthy_threshold
      healthy_threshold   = var.glb_hc_healthy_threshold
      http = {
        port         = var.atlantis_port
        request_path = "/healthz"
        proxy_header = "NONE"
      }
    }
  }
  protocol = "HTTPS"
  ssl_certificates = {
    managed_configs = {
      default = {
        description = "Atlantis VM SSL certificate."
        domains = [data.terraform_remote_state.vpc.outputs.atlantis_domain]
      }
    }
  }
  urlmap_config = {
    default_url_redirect = {
      host          = data.terraform_remote_state.vpc.outputs.atlantis_domain
      https         = true
      response_code = "MOVED_PERMANENTLY_DEFAULT"
      strip_query   = false
    }
    host_rules = [{
      hosts        = [data.terraform_remote_state.vpc.outputs.atlantis_domain]
      path_matcher = "public"
    }]
    path_matchers = {
      public = {
        default_service = "iap"
        path_rules = [{
          paths   = ["/events"]
          service = "default"
        }]
      }
    }
  }
}
