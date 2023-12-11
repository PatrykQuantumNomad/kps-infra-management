/**
 * IAM resources for Workstation Cluster module
 *
 * Copyright 2023 Translucent Computing Inc.
 */

resource "google_workstations_workstation_config_iam_binding" "authoritative" {
  provider = google-beta
  for_each = merge(flatten([for k1, v1 in var.workstation_configs : { for k2, v2 in v1.iam :
    "${k1}-${k2}" => {
      workstation_config_id = k1
      role                  = k2
      members               = v2
  } }])...)
  project                = google_workstations_workstation_config.configs[each.value.workstation_config_id].project
  location               = google_workstations_workstation_config.configs[each.value.workstation_config_id].location
  workstation_cluster_id = google_workstations_workstation_config.configs[each.value.workstation_config_id].workstation_cluster_id
  workstation_config_id  = google_workstations_workstation_config.configs[each.value.workstation_config_id].workstation_config_id
  role                   = each.value.role
  members                = each.value.members
}

resource "google_workstations_workstation_config_iam_binding" "bindings" {
  provider = google-beta
  for_each = merge(flatten([for k1, v1 in var.workstation_configs : { for k2, v2 in v1.iam_bindings :
    "${k1}-${k2}" => merge(v2, {
      workstation_config_id = k1
  }) }])...)
  project                = google_workstations_workstation_config.configs[each.value.workstation_config_id].project
  location               = google_workstations_workstation_config.configs[each.value.workstation_config_id].location
  workstation_cluster_id = google_workstations_workstation_config.configs[each.value.workstation_config_id].workstation_cluster_id
  workstation_config_id  = google_workstations_workstation_config.configs[each.value.workstation_config_id].workstation_config_id
  role                   = each.value.role
  members                = each.value.members
}

resource "google_workstations_workstation_config_iam_member" "bindings" {
  provider = google-beta
  for_each = merge(flatten([for k1, v1 in var.workstation_configs : { for k2, v2 in v1.iam_bindings_additive :
    "${k1}-${k2}" => merge(v2, {
      workstation_config_id = k1
  }) }])...)
  project                = google_workstations_workstation_config.configs[each.value.workstation_config_id].project
  location               = google_workstations_workstation_config.configs[each.value.workstation_config_id].location
  workstation_cluster_id = google_workstations_workstation_config.configs[each.value.workstation_config_id].workstation_cluster_id
  workstation_config_id  = google_workstations_workstation_config.configs[each.value.workstation_config_id].workstation_config_id
  role                   = each.value.role
  member                 = each.value.member
}

resource "google_workstations_workstation_iam_binding" "authoritative" {
  provider = google-beta
  for_each = merge(flatten([for k1, v1 in var.workstation_configs : [for k2, v2 in v1.workstations :
    { for k3, v3 in v2.iam : "${k1}-${k2}-${k3}" => {
      workstation_config_id = k1
      workstation_id        = k2
      role                  = k3
      members               = v3
  } }]])...)
  project                = google_workstations_workstation.workstations["${each.value.workstation_config_id}-${each.value.workstation_id}"].project
  location               = google_workstations_workstation.workstations["${each.value.workstation_config_id}-${each.value.workstation_id}"].location
  workstation_cluster_id = google_workstations_workstation.workstations["${each.value.workstation_config_id}-${each.value.workstation_id}"].workstation_cluster_id
  workstation_config_id  = google_workstations_workstation.workstations["${each.value.workstation_config_id}-${each.value.workstation_id}"].workstation_config_id
  workstation_id         = google_workstations_workstation.workstations["${each.value.workstation_config_id}-${each.value.workstation_id}"].workstation_id
  role                   = each.value.role
  members                = each.value.members
}

resource "google_workstations_workstation_iam_binding" "bindings" {
  provider = google-beta
  for_each = merge(flatten([for k1, v1 in var.workstation_configs : [for k2, v2 in v1.workstations :
    { for k3, v3 in v2.iam_bindings : "${k1}-${k2}-${k3}" => merge(v3, {
      workstation_config_id = k1
      workstation_id        = k2
  }) }]])...)
  project                = google_workstations_workstation.workstations["${each.value.workstation_config_id}-${each.value.workstation_id}"].project
  location               = google_workstations_workstation.workstations["${each.value.workstation_config_id}-${each.value.workstation_id}"].location
  workstation_cluster_id = google_workstations_workstation.workstations["${each.value.workstation_config_id}-${each.value.workstation_id}"].workstation_cluster_id
  workstation_config_id  = google_workstations_workstation.workstations["${each.value.workstation_config_id}-${each.value.workstation_id}"].workstation_config_id
  workstation_id         = google_workstations_workstation.workstations["${each.value.workstation_config_id}-${each.value.workstation_id}"].workstation_id
  role                   = each.value.role
  members                = each.value.members
}

resource "google_workstations_workstation_iam_member" "bindings" {
  provider = google-beta
  for_each = merge(flatten([for k1, v1 in var.workstation_configs : [for k2, v2 in v1.workstations :
    { for k3, v3 in v2.iam_bindings_additive : "${k1}-${k2}-${k3}" => merge(v3, {
      workstation_config_id = k1
      workstation_id        = k2
  }) }]])...)
  project                = google_workstations_workstation.workstations["${each.value.workstation_config_id}-${each.value.workstation_id}"].project
  location               = google_workstations_workstation.workstations["${each.value.workstation_config_id}-${each.value.workstation_id}"].location
  workstation_cluster_id = google_workstations_workstation.workstations["${each.value.workstation_config_id}-${each.value.workstation_id}"].workstation_cluster_id
  workstation_config_id  = google_workstations_workstation.workstations["${each.value.workstation_config_id}-${each.value.workstation_id}"].workstation_config_id
  workstation_id         = google_workstations_workstation.workstations["${each.value.workstation_config_id}-${each.value.workstation_id}"].workstation_id
  role                   = each.value.role
  member                 = each.value.member
}
