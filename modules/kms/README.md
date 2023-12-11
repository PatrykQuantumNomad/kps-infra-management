# Google KMS Module

This module allows creating and managing KMS crypto keys and IAM bindings at both the keyring and crypto key level. An existing keyring can be used, or a new one can be created and managed by the module if needed.

When using an existing keyring be mindful about applying IAM bindings, as all bindings used by this module are authoritative, and you might inadvertently override bindings managed by the keyring creator.

## Examples

### Using an existing keyring

```hcl
module "kms" {
  source     = "../modules/kms"
  project_id = "my-project"
  iam = {
    "roles/cloudkms.admin" = ["user:user1@example.com"]
  }
  keyring        = { location = "europe-west1", name = "test" }
  keyring_create = false
  keys           = { key-a = {}, key-b = {}, key-c = {} }
}
```

### Keyring creation and crypto key rotation and IAM roles

```hcl
module "kms" {
  source     = "../modules/kms"
  project_id = "my-project"
  keyring = {
    location = "europe-west1"
    name     = "test"
  }
  keys = {
    key-a = {
      iam = {
        "roles/cloudkms.admin" = ["user:user3@example.com"]
      }
    }
    key-b = {
      rotation_period = "604800s"
      iam_bindings_additive = {
        key-b-iam1 = {
          key    = "key-b"
          member = "user:am1@example.com"
          role   = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
        }
      }
    }
    key-c = {
      labels = {
        env = "test"
      }
    }
  }
}
```

### Crypto key purpose

```hcl
module "kms" {
  source     = "../modules/kms"
  project_id = "my-project"
  keyring = {
    location = "europe-west1"
    name     = "test"
  }
  keys = {
    key-a = {
      purpose = "ASYMMETRIC_SIGN"
      version_template = {
        algorithm        = "EC_SIGN_P384_SHA384"
        protection_level = "HSM"
      }
    }
  }
}
```

### Import job

```hcl
module "kms" {
  source     = "../modules/kms"
  project_id = "my-project"
  keyring = {
    location = "europe-west1"
    name     = "test"
  }
  import_job = {
    id               = "my-import-job"
    import_method    = "RSA_OAEP_3072_SHA1_AES_256"
    protection_level = "SOFTWARE"
  }
}
```

<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| iam | Keyring IAM bindings in {ROLE => [MEMBERS]} format. | `map(list(string))` | `{}` | no |
| iam\_bindings | Authoritative IAM bindings in {KEY => {role = ROLE, members = [], condition = {}}}. Keys are arbitrary. | <pre>map(object({<br>    members = list(string)<br>    role    = string<br>    condition = optional(object({<br>      expression  = string<br>      title       = string<br>      description = optional(string)<br>    }))<br>  }))</pre> | `{}` | no |
| iam\_bindings\_additive | Keyring individual additive IAM bindings. Keys are arbitrary. | <pre>map(object({<br>    member = string<br>    role   = string<br>    condition = optional(object({<br>      expression  = string<br>      title       = string<br>      description = optional(string)<br>    }))<br>  }))</pre> | `{}` | no |
| import\_job | Keyring import job attributes. | <pre>object({<br>    id               = string<br>    import_method    = string<br>    protection_level = string<br>  })</pre> | `null` | no |
| keyring | Keyring attributes. | <pre>object({<br>    location = string<br>    name     = string<br>  })</pre> | n/a | yes |
| keyring\_create | Set to false to manage keys and IAM bindings in an existing keyring. | `bool` | `true` | no |
| keys | Key names and base attributes. Set attributes to null if not needed. | <pre>map(object({<br>    rotation_period               = optional(string)<br>    labels                        = optional(map(string))<br>    purpose                       = optional(string, "ENCRYPT_DECRYPT")<br>    skip_initial_version_creation = optional(bool, false)<br>    version_template = optional(object({<br>      algorithm        = string<br>      protection_level = optional(string, "SOFTWARE")<br>    }))<br><br>    iam = optional(map(list(string)), {})<br>    iam_bindings = optional(map(object({<br>      members = list(string)<br>      role    = string<br>      condition = optional(object({<br>        expression  = string<br>        title       = string<br>        description = optional(string)<br>      }))<br>    })), {})<br>    iam_bindings_additive = optional(map(object({<br>      member = string<br>      role   = string<br>      condition = optional(object({<br>        expression  = string<br>        title       = string<br>        description = optional(string)<br>      }))<br>    })), {})<br>  }))</pre> | `{}` | no |
| project\_id | Project id where the keyring will be created. | `string` | n/a | yes |
| tag\_bindings | Tag bindings for this keyring, in key => tag value id format. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | Fully qualified keyring id. |
| import\_job | Keyring import job resources. |
| key\_ids | Fully qualified key ids. |
| keyring | Keyring resource. |
| keys | Key resources. |
| location | Keyring location. |
| name | Keyring name. |

<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
