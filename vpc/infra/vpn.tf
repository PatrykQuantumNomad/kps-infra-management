# /**
#  * VPN resource for GKE and Cloud Build
#  * Should be comment out initially.
#  * Apply when GKE has been deployed
#  *
#  * Copyright 2023 Translucent Computing Inc.
#  */


# module "vpn_gke" {
#   source     = "../../../../../../modules/net_vpn_ha"
#   project_id = var.project_id
#   region     = var.region
#   name       = "gke-to-cloud-build"
#   network    = module.vpc.self_link
#   peer_gateways = {
#     default = { gcp = module.vpn_cloud_build.self_link }
#   }
#   router_config = {
#     asn = 64514
#   }
#   tunnels = {
#     remote-0 = {
#       bgp_peer = {
#         address = "169.254.1.1"
#         asn     = 64513
#         custom_advertise = {
#           all_subnets          = false
#           all_vpc_subnets      = false
#           all_peer_vpc_subnets = false
#           ip_ranges = {
#             "${var.kubert_gke_master_cidr_block}" = "gke"
#           }
#         }
#       }
#       bgp_session_range     = "169.254.1.2/30"
#       vpn_gateway_interface = 0
#     }
#     remote-1 = {
#       bgp_peer = {
#         address = "169.254.2.1"
#         asn     = 64513
#         custom_advertise = {
#           all_subnets          = false
#           all_vpc_subnets      = false
#           all_peer_vpc_subnets = false
#           ip_ranges = {
#             "${var.kubert_gke_master_cidr_block}" = "gke"
#           }
#         }
#       }
#       bgp_session_range     = "169.254.2.2/30"
#       vpn_gateway_interface = 1
#     }
#   }
# }

# module "vpn_cloud_build" {
#   source     = "../../../../../../modules/net_vpn_ha"
#   project_id = var.project_id
#   region     = var.region
#   name       = "cloud-build-to-gke"
#   network    = module.private_pool_peering_vpc.self_link
#   peer_gateways = {
#     default = { gcp = module.vpn_gke.self_link }
#   }
#   router_config = {
#     asn = 64513
#   }
#   tunnels = {
#     remote-0 = {
#       bgp_peer = {
#         address = "169.254.1.2"
#         asn     = 64514
#         custom_advertise = {
#           all_subnets          = false
#           all_vpc_subnets      = false
#           all_peer_vpc_subnets = false
#           ip_ranges = {
#             "${var.private_pool_address_range}" = "cloud-build"
#           }
#         }
#       }
#       bgp_session_range     = "169.254.1.1/30"
#       shared_secret         = module.vpn_gke.random_secret
#       vpn_gateway_interface = 0
#     }
#     remote-1 = {
#       bgp_peer = {
#         address = "169.254.2.2"
#         asn     = 64514
#         custom_advertise = {
#           all_subnets          = false
#           all_vpc_subnets      = false
#           all_peer_vpc_subnets = false
#           ip_ranges = {
#             "${var.private_pool_address_range}" = "cloud-build"
#           }
#         }
#       }
#       bgp_session_range     = "169.254.2.1/30"
#       shared_secret         = module.vpn_gke.random_secret
#       vpn_gateway_interface = 1
#     }
#   }
# }
