variable "predefined_roles" {
  description = "List of GCP predefined roles with optional IAM conditions to assign to the group principals"
  type = list(object({
    role = string
    condition = optional(object({
      title       = string
      description = string
      expression  = string
    }))
  }))
  default = []

  validation {
    condition = alltrue([
      for role in var.predefined_roles :
      trimspace(role.role) != "" &&
      (
        role.condition == null || (
          trimspace(role.condition.title) != "" &&
          trimspace(role.condition.description) != "" &&
          trimspace(role.condition.expression) != ""
        )
      )
    ])
    error_message = "Each predefined_roles entry must include a non-empty role. If condition is provided, condition.title, condition.description, and condition.expression must be non-empty."
  }
}

variable "custom_roles" {
  description = "List of custom GCP roles to create and assign, with optional IAM conditions for the assignment"
  type = list(object({
    role_id     = string
    title       = string
    description = string
    permissions = list(string)
    stage       = string
    condition = optional(object({
      title       = string
      description = string
      expression  = string
    }))
  }))
  default = []

  validation {
    condition = alltrue([
      for role in var.custom_roles :
      trimspace(role.role_id) != "" &&
      trimspace(role.title) != "" &&
      trimspace(role.description) != "" &&
      length(role.permissions) > 0 &&
      trimspace(role.stage) != "" &&
      (
        role.condition == null || (
          trimspace(role.condition.title) != "" &&
          trimspace(role.condition.description) != "" &&
          trimspace(role.condition.expression) != ""
        )
      )
    ])
    error_message = "Each custom_roles entry must include non-empty role metadata and at least one permission. If condition is provided, condition.title, condition.description, and condition.expression must be non-empty."
  }
}

variable "group_principals" {
  description = "List of GCP group principals (e.g., 'group:example@example.com') to assign roles to"
  type        = list(string)
  default     = []
}

variable "user_principals" {
  description = "List of GCP user principals (e.g., 'user:example@example.com') to assign roles to"
  type        = list(string)
  default     = []
}

variable "service_account_members" {
  description = "List of GCP service account IAM members (e.g., 'serviceAccount:name@project.iam.gserviceaccount.com') to assign roles to"
  type        = list(string)
  default     = []
}

variable "project_id" {
  description = "The GCP project ID to assign permissions at. Exactly one of project_id, folder_id, or organization_id-only organization scope must be selected."
  type        = string
  default     = null
}

variable "folder_id" {
  description = "The GCP folder ID to assign permissions at. Leave null with organization_id set to assign at organization scope."
  type        = string
  default     = null
}

variable "organization_id" {
  description = "The GCP organization ID. Required when using folder_id to create custom roles at organization level, or when folder_id is null for organization-scope assignments."
  type        = string
  default     = null
}

variable "scope_type" {
  description = "Optional declared target scope type. If provided, it must match the scope inferred from project_id, folder_id, and organization_id."
  type        = string
  default     = null

  validation {
    condition     = var.scope_type == null ? true : contains(["PROJECT", "FOLDER", "ORGANIZATION"], upper(trimspace(var.scope_type)))
    error_message = "scope_type must be one of PROJECT, FOLDER, or ORGANIZATION when provided."
  }
}

variable "jit_enabled" {
  description = "Whether to create JIT PAM entitlements instead of regular IAM assignments."
  type        = bool
  default     = false
}

variable "jit_require_justification" {
  description = "Whether PAM activation requests must include justification."
  type        = bool
  default     = false
}

variable "jit_max_activation_duration_seconds" {
  description = "Maximum PAM activation duration, in seconds."
  type        = number
  default     = 3600
}

variable "jit_approval_group_principals" {
  description = "List of group principals that can approve PAM activation requests. If empty, no approval workflow is configured."
  type        = list(string)
  default     = []
}

variable "jit_approval_user_principals" {
  description = "List of user principals that can approve PAM activation requests. If empty, no approval workflow is configured."
  type        = list(string)
  default     = []
}

variable "jit_entitlement_prefix" {
  description = "Prefix to use for the JIT entitlement ID"
  type        = string
  default     = null
}
