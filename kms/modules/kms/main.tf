/*
    Copyright 2023 Translucent Computing Inc

    Terraform code developed to create the KMS resources.
*/

# Create KMS KeyRing
resource "google_kms_key_ring" "this" {
  name     = var.keyring_name
  location = var.location
}

# Create KMS key
resource "google_kms_crypto_key" "this" {
  name            = var.key_name
  key_ring        = google_kms_key_ring.this.id
  rotation_period = var.rotation_period

  lifecycle {
    prevent_destroy = true
  }
}