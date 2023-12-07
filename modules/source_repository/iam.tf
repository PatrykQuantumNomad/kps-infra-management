/**
 * IAM resources for Source repoistory module
 *
 * Copyright 2023 Translucent Computing Inc.
 */

locals {
  _group_iam_roles = distinct(flatten(values(var.group_iam)))
  _group_iam = {
    for r in local._group_iam_roles : r => [
      for k, v in var.group_iam : "group:${k}" if try(index(v, r), null) != null
    ]
  }
  iam = {
    for role in distinct(concat(keys(var.iam), keys(local._group_iam))) :
    role => concat(
      try(var.iam[role], []),
      try(local._group_iam[role], [])
    )
  }
}

resource "google_sourcerepo_repository_iam_binding" "authoritative" {
  for_each   = local.iam
  project    = var.project_id
  repository = google_sourcerepo_repository.default.name
  role       = each.key
  members    = each.value
}

resource "google_sourcerepo_repository_iam_binding" "bindings" {
  for_each   = var.iam_bindings
  project    = var.project_id
  repository = google_sourcerepo_repository.default.name
  role       = each.value.role
  members    = each.value.members
  dynamic "condition" {
    for_each = each.value.condition == null ? [] : [""]
    content {
      expression  = each.value.condition.expression
      title       = each.value.condition.title
      description = each.value.condition.description
    }
  }
}

resource "google_sourcerepo_repository_iam_member" "bindings" {
  for_each   = var.iam_bindings_additive
  project    = var.project_id
  repository = google_sourcerepo_repository.default.name
  role       = each.value.role
  member     = each.value.member
  dynamic "condition" {
    for_each = each.value.condition == null ? [] : [""]
    content {
      expression  = each.value.condition.expression
      title       = each.value.condition.title
      description = each.value.condition.description
    }
  }
}
