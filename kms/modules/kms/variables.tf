variable "keyring_name" {
  type        = string
  description = "The resource name for the KeyRing."
  validation {
    condition     = can(regex("^[a-z]([a-z0-9-]{0,61}[a-z0-9])?$", var.keyring_name))
    error_message = "The keyring name must start with a lowercase letter, end with a number or lowercase letter, can only contain lowercase letters, numbers, and hyphens, can't have a hyphen followed by a period in sequence, and must be 1-63 characters."
  }
}

variable "location" {
  type        = string
  description = "The location for the KeyRing."
  default     = "northamerica-northeast2"
  validation {
    condition = contains(["northamerica-northeast1", "northamerica-northeast2", "us-central1",
    "us-east1", "us-east4", "us-east5", "us-west1", "us-west2", "us-west3", "us-west4"], var.gcp_location)
    error_message = "Not a valid GCP location for northamerica region."
  }
}

variable "key_name" {
  type        = string
  description = "The resource name for the CryptoKey."
  validation {
    condition     = can(regex("^[a-z]([a-z0-9-]{0,61}[a-z0-9])?$", var.key_name))
    error_message = "The key name must start with a lowercase letter, end with a number or lowercase letter, can only contain lowercase letters, numbers, and hyphens, can't have a hyphen followed by a period in sequence, and must be 1-63 characters."
  }
}

variable "rotation_period" {
  type        = string
  description = "Every time this period passes, generate a new CryptoKeyVersion and set it as the primary. The first rotation will take place after the specified period."
  validation {
    condition     = can(regex("(^[0-9]{9,}[dhmsy]?)$", var.rotation_period))
    error_message = "The rotation period has the format of a decimal number with up to 9 fractional digits, followed by the letter s (seconds), m (minutes), h (hours), d (days) and y (years). It must be greater than a day."
  }
}