# Output for every KMS KeyRing created
output "kms_keyring" {
  value       = google_kms_key_ring.this.id
  description = "Output for keyring"
}

# Output for every KMS Crypto Key created
output "kms_key" {
  value       = google_kms_crypto_key.this.id
  description = "Output for crypto key"
}