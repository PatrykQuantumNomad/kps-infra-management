/**
 * Outputs for KMS module
 *
 * Copyright 2023 Translucent Computing Inc.
 */

output "id" {
  description = "Fully qualified keyring id."
  value       = local.keyring.id
  depends_on = [
    google_kms_key_ring_iam_binding.authoritative,
    google_kms_key_ring_iam_binding.bindings
  ]
}

output "import_job" {
  description = "Keyring import job resources."
  value       = google_kms_key_ring_import_job.default
  depends_on = [
    google_kms_key_ring_iam_binding.authoritative,
    google_kms_key_ring_iam_binding.bindings
  ]
}

output "key_ids" {
  description = "Fully qualified key ids."
  value = {
    for name, resource in google_kms_crypto_key.default :
    name => resource.id
  }
  depends_on = [
    google_kms_crypto_key_iam_binding.authoritative,
    google_kms_crypto_key_iam_binding.bindings
  ]
}

output "keyring" {
  description = "Keyring resource."
  value       = local.keyring
  depends_on = [
    google_kms_key_ring_iam_binding.authoritative,
    google_kms_key_ring_iam_binding.bindings
  ]
}

output "keys" {
  description = "Key resources."
  value       = google_kms_crypto_key.default
  depends_on = [
    google_kms_crypto_key_iam_binding.authoritative,
    google_kms_crypto_key_iam_binding.bindings
  ]
}

output "location" {
  description = "Keyring location."
  value       = local.keyring.location
  depends_on = [
    google_kms_key_ring_iam_binding.authoritative,
    google_kms_key_ring_iam_binding.bindings
  ]
}

output "name" {
  description = "Keyring name."
  value       = local.keyring.name
  depends_on = [
    google_kms_key_ring_iam_binding.authoritative,
    google_kms_key_ring_iam_binding.bindings
  ]
}
