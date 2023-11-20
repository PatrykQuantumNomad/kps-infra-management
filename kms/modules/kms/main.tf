/*
    Copyright 2023 Translucent Computing Inc

    Terraform code developed to create the KMS resources.
*/

# Create KMS KeyRing
resource "google_kms_key_ring" "this" {
  name = var.keyring_name
  location = var.location
}

# Create KMS key
resource "google_kms_crypto_key" "this" {
  name = var.key_name
  key_ring = google_kms_key_ring.this.id
  rotation_period = var.rotation_period

  lifecycle {
    prevent_destroy = true
  }
}

# Get project number
data "google_project" "project" {}

# Binding IAM policy to default GKE service account
resource "google_kms_crypto_key_iam_binding" "this" {
  crypto_key_id = google_kms_crypto_key.this.id
  role = "roles/cloudkms.cryptoKeyEncrypter"
  members = [
    "serviceaccount:service-${data.google_iam_policy.project.number}@container-engine-robot.iam.gserviceaccount.com",
  ]
}