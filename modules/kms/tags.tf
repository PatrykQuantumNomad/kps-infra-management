/**
 * KMS tag resources
 *
 * Copyright 2023 Translucent Computing Inc.
 */


resource "google_tags_tag_binding" "binding" {
  for_each  = var.tag_bindings
  parent    = "//cloudresourcemanager.googleapis.com/${local.keyring.id}"
  tag_value = each.value
}
