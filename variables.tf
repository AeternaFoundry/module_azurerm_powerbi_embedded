variable "powerbi_embeddeds" {
  description = <<EOT
Map of powerbi_embeddeds, attributes below
Required:
    - administrators
    - location
    - name
    - resource_group_name
    - sku_name
Optional:
    - mode
    - tags
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    administrators      = set(string)
    location            = string
    name                = string
    resource_group_name = string
    sku_name            = string
    mode                = optional(string)
    tags                = optional(map(string))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.powerbi_embeddeds : (
        can(regex("^[a-z][a-z0-9]{3,63}$", v.name))
      )
    ])
    error_message = "must be between 4 and 64 characters in length and starts with a letter and contains only lowercase letters or numbers"
  }
  validation {
    condition = alltrue([
      for k, v in var.powerbi_embeddeds : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.powerbi_embeddeds : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.powerbi_embeddeds : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.powerbi_embeddeds : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.powerbi_embeddeds : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.powerbi_embeddeds : (
        contains(["A1", "A2", "A3", "A4", "A5", "A6", "A7", "A8"], v.sku_name)
      )
    ])
    error_message = "must be one of: \"A1\", \"A2\", \"A3\", \"A4\", \"A5\", \"A6\", \"A7\", \"A8\""
  }
  validation {
    condition = alltrue([
      for k, v in var.powerbi_embeddeds : (
        alltrue([for x in v.administrators : (can(regex("^[a-zA-Z0-9_.+-]+@[a-zA-Z0-9-]+\\.[a-zA-Z0-9-.]+$", x))) || (can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", x)))])
      )
    ])
    error_message = "any of: isn't a valid email address; must be a valid UUID"
  }
  validation {
    condition = alltrue([
      for k, v in var.powerbi_embeddeds : (
        v.mode == null || (contains(["Gen1", "Gen2"], v.mode))
      )
    ])
    error_message = "must be one of: \"Gen1\", \"Gen2\""
  }
  validation {
    condition = alltrue([
      for k, v in var.powerbi_embeddeds : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 3 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

