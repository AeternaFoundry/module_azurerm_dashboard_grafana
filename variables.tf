variable "dashboard_grafanas" {
  description = <<EOT
Map of dashboard_grafanas, attributes below
Required:
    - grafana_major_version
    - location
    - name
    - resource_group_name
Optional:
    - api_key_enabled
    - auto_generated_domain_name_label_scope
    - deterministic_outbound_ip_enabled
    - public_network_access_enabled
    - sku
    - sku_size
    - tags
    - zone_redundancy_enabled
    - azure_monitor_workspace_integrations (block):
        - resource_id (required)
    - identity (block):
        - identity_ids (optional)
        - type (required)
    - smtp (block):
        - enabled (optional)
        - from_address (required)
        - from_name (optional)
        - host (required)
        - password (required)
        - start_tls_policy (required)
        - user (required)
        - verification_skip_enabled (optional)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    grafana_major_version                  = string
    location                               = string
    name                                   = string
    resource_group_name                    = string
    api_key_enabled                        = optional(bool)
    auto_generated_domain_name_label_scope = optional(string)
    deterministic_outbound_ip_enabled      = optional(bool)
    public_network_access_enabled          = optional(bool)
    sku                                    = optional(string)
    sku_size                               = optional(string)
    tags                                   = optional(map(string))
    zone_redundancy_enabled                = optional(bool)
    azure_monitor_workspace_integrations = optional(list(object({
      resource_id = string
    })))
    identity = optional(object({
      identity_ids = optional(set(string))
      type         = string
    }))
    smtp = optional(object({
      enabled                   = optional(bool)
      from_address              = string
      from_name                 = optional(string)
      host                      = string
      password                  = string
      start_tls_policy          = string
      user                      = string
      verification_skip_enabled = optional(bool)
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.dashboard_grafanas : (
        can(regex("^[a-zA-Z][-a-zA-Z\\d]{0,21}[a-zA-Z\\d]$", v.name))
      )
    ])
    error_message = "The name length must be from 2 to 23 characters. The name can only contain letters, numbers and dashes, and it must begin with a letter and end with a letter or digit."
  }
  validation {
    condition = alltrue([
      for k, v in var.dashboard_grafanas : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.dashboard_grafanas : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.dashboard_grafanas : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.dashboard_grafanas : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.dashboard_grafanas : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.dashboard_grafanas : (
        v.auto_generated_domain_name_label_scope == null || (contains(["TenantReuse"], v.auto_generated_domain_name_label_scope))
      )
    ])
    error_message = "must be one of: \"TenantReuse\""
  }
  validation {
    condition = alltrue([
      for k, v in var.dashboard_grafanas : (
        v.smtp == null || (length(v.smtp.from_address) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.dashboard_grafanas : (
        v.smtp == null || (v.smtp.from_name == null || (length(v.smtp.from_name) > 0))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.dashboard_grafanas : (
        v.smtp == null || (length(v.smtp.host) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.dashboard_grafanas : (
        v.smtp == null || (length(v.smtp.user) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.dashboard_grafanas : (
        v.smtp == null || (contains(["MandatoryStartTLS", "NoStartTLS", "OpportunisticStartTLS"], v.smtp.start_tls_policy))
      )
    ])
    error_message = "must be one of: \"MandatoryStartTLS\", \"NoStartTLS\", \"OpportunisticStartTLS\""
  }
  validation {
    condition = alltrue([
      for k, v in var.dashboard_grafanas : (
        v.azure_monitor_workspace_integrations == null || alltrue([for item in v.azure_monitor_workspace_integrations : (length(item.resource_id) > 0)])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.dashboard_grafanas : (
        v.identity == null || (contains(["UserAssigned", "SystemAssigned"], v.identity.type))
      )
    ])
    error_message = "must be one of: \"UserAssigned\", \"SystemAssigned\""
  }
  validation {
    condition = alltrue([
      for k, v in var.dashboard_grafanas : (
        v.identity == null || (v.identity.identity_ids == null || (alltrue([for x in v.identity.identity_ids : can(regex("^(/[^/]+/[^/]+)+$", x))])))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.dashboard_grafanas : (
        contains(["12", "13"], v.grafana_major_version)
      )
    ])
    error_message = "must be one of: \"12\", \"13\""
  }
  validation {
    condition = alltrue([
      for k, v in var.dashboard_grafanas : (
        v.sku == null || (contains(["Standard"], v.sku))
      )
    ])
    error_message = "must be one of: \"Standard\""
  }
  validation {
    condition = alltrue([
      for k, v in var.dashboard_grafanas : (
        v.sku_size == null || (contains(["X1", "X2"], v.sku_size))
      )
    ])
    error_message = "must be one of: \"X1\", \"X2\""
  }
  validation {
    condition = alltrue([
      for k, v in var.dashboard_grafanas : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 3 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

