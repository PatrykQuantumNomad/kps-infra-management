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