/**
 * Resources to update a group with memebers.
 *
 * Copyright 2023 Translucent Computing Inc.
 */

locals {
  # Flatten the member-role pairs
  member_role_pairs = flatten([
    for member in var.group_members_roles : [
      for role in member.roles : {
        "member" = member.member
        "role"   = role
      }
    ]
  ])
}


data "google_cloud_identity_group_lookup" "devops_group" {
  group_key {
    id = var.group_key
  }
}

# Update the TC DevOps group - Add members
resource "google_cloud_identity_group_membership" "members" {
  for_each = { for member in var.group_members_roles : member.member => member }
  group    = data.google_cloud_identity_group_lookup.devops_group.name

  preferred_member_key {
    id = each.key
  }

  roles {
    name = "MEMBER"
  }
}

# Apply project IAM roles to each member, creating a resource per role
resource "google_project_iam_member" "project_iam_roles" {
  for_each   = {for idx, mr in local.member_role_pairs : "${mr["member"]}_${mr["role"]}" => mr}
  project = var.project_id
  role    = each.value.role
  member  = "user:${each.value.member}"
}

# Update the TC DevOps group - Add only managers
resource "google_cloud_identity_group_membership" "manager" {
  for_each = toset(var.group_managers)
  group    = data.google_cloud_identity_group_lookup.devops_group.name
  preferred_member_key {
    id = each.value
  }
  roles { name = "MEMBER" }
  roles { name = "MANAGER" }
}
