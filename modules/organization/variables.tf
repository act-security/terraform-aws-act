variable "deployment_id" {
  description = "The deployment ID from the Act onboarding values. It names the StackSet `ActSecurity-Connector-<deployment_id>`, which is how Act finds it."
  type        = string
}

variable "role_name" {
  description = "Name of the role in this account, `role_name` from the Act onboarding values."
  type        = string
}

variable "member_role_name" {
  description = "Name of the role in each member account, `member_role_name` from the Act onboarding values. Null uses `role_name`."
  type        = string
  default     = null
}

variable "member_role_path" {
  description = "IAM path of the member roles, `member_role_path` from the Act onboarding values."
  type        = string
  default     = "/"
  nullable    = false
}

variable "external_id" {
  description = "The external ID every Act role's trust policy requires, `external_id` from the Act onboarding values. Not a secret."
  type        = string
}

variable "act_principal_arn" {
  description = "The Act principal the roles trust, `act_principal_arn` from the Act onboarding values."
  type        = string
}

variable "deprecated_principal_arns" {
  description = "Act principals being retired that the roles keep trusting during a rotation, `deprecated_principal_arns` from the Act onboarding values."
  type        = list(string)
  default     = []
  nullable    = false
}

variable "root_id" {
  description = "The organization root, `r-...`, to cover every account. Set this or `organizational_unit_ids`. From the management account both can be left out and the module covers the root."
  type        = string
  default     = null
}

variable "organizational_unit_ids" {
  description = "The organizational units to cover, `ou-...`. Set this or `root_id`. To leave a unit out, list the others."
  type        = set(string)
  default     = []
  nullable    = false
}

variable "excluded_account_ids" {
  description = "Member accounts the StackSet skips, as 12-digit IDs. Pass the same list to `excluded_account_ids` of `act_aws_organization_deployment`."
  type        = set(string)
  default     = []
  nullable    = false
}

variable "call_as" {
  description = "`SELF` in the management account, `DELEGATED_ADMIN` in a CloudFormation StackSets delegated administrator account."
  type        = string
  default     = "SELF"
  nullable    = false

  validation {
    condition     = contains(["SELF", "DELEGATED_ADMIN"], var.call_as)
    error_message = "call_as must be SELF or DELEGATED_ADMIN."
  }
}

variable "permission_groups" {
  description = "The permission groups to grant every Act role, each set to {}: `kubernetes`, `cloudtrail_logs` (optionally `{ bucket = \"<name>\" }` to limit log reads to that bucket) and `ai_services`. A group left out is not granted, and `{}` grants none. When set, it decides every group and the bucket, and `enable_eks_cluster_access` and `cloudtrail_bucket_name` are ignored. Null grants every group, as the Act console does by default."
  type        = any
  default     = null
}

variable "enable_eks_cluster_access" {
  description = "See access inside your EKS clusters. If turned off, Act sees your EKS clusters but not the access inside them. Ignored when `permission_groups` is set."
  type        = bool
  default     = true
  nullable    = false
}

variable "cloudtrail_bucket_name" {
  description = "The S3 bucket your CloudTrail trail writes logs to. `*` lets Act read logs under `AWSLogs/` in any bucket. Ignored when `permission_groups` is set."
  type        = string
  default     = "*"
  nullable    = false
}

variable "management_permissions_boundary_policy" {
  description = "Name of a customer managed IAM policy, with an optional path (`Name`, `team/Name` or `/team/Name`), attached as the permissions boundary of the Act role in this account. The ARN is built from this account, so a customer managed policy must already exist here under the same name and path. An AWS managed policy can be given as its ARN (`arn:aws:iam::aws:policy/Name`), used as-is in every account with no per-account preparation. An ARN with an account ID is not accepted. Null sets no boundary. Do not combine with `permissions_boundary_policy` or `permissions_boundary_arn`."
  type        = string
  default     = null

  validation {
    condition     = var.management_permissions_boundary_policy == null || can(regex("^/?([A-Za-z0-9+=,.@_-]+/)*[A-Za-z0-9+=,.@_-]{1,128}$", var.management_permissions_boundary_policy)) || can(regex("^arn:aws(-cn|-us-gov)?:iam::aws:policy/([A-Za-z0-9+=,.@_-]+/)*[A-Za-z0-9+=,.@_-]{1,128}$", var.management_permissions_boundary_policy))
    error_message = "management_permissions_boundary_policy must be a customer managed policy name with an optional path, such as Name, team/Name or /team/Name, or the ARN of an AWS managed policy, such as arn:aws:iam::aws:policy/Name. An ARN with an account ID is not accepted."
  }
}

variable "member_permissions_boundary_policy" {
  description = "Name of a customer managed IAM policy, with an optional path (`Name`, `team/Name` or `/team/Name`), attached as the permissions boundary of the Act role in every member account. The ARN is built per account, so a customer managed policy must already exist in every member account under the same name and path before apply; a StackSet instance in an account without it fails, including accounts the StackSet deploys to automatically later. An AWS managed policy can be given as its ARN (`arn:aws:iam::aws:policy/Name`), used as-is in every account with no per-account preparation. An ARN with an account ID is not accepted. Null sets no boundary. Do not combine with `permissions_boundary_policy` or `permissions_boundary_arn`."
  type        = string
  default     = null

  validation {
    condition     = var.member_permissions_boundary_policy == null || can(regex("^/?([A-Za-z0-9+=,.@_-]+/)*[A-Za-z0-9+=,.@_-]{1,128}$", var.member_permissions_boundary_policy)) || can(regex("^arn:aws(-cn|-us-gov)?:iam::aws:policy/([A-Za-z0-9+=,.@_-]+/)*[A-Za-z0-9+=,.@_-]{1,128}$", var.member_permissions_boundary_policy))
    error_message = "member_permissions_boundary_policy must be a customer managed policy name with an optional path, such as Name, team/Name or /team/Name, or the ARN of an AWS managed policy, such as arn:aws:iam::aws:policy/Name. An ARN with an account ID is not accepted."
  }
}

variable "permissions_boundary_arn" {
  description = "Deprecated, use `management_permissions_boundary_policy`. ARN of a permissions boundary to attach to the role in this account only. Do not combine with `management_permissions_boundary_policy` or `member_permissions_boundary_policy`."
  type        = string
  default     = null
}

variable "permissions_boundary_policy" {
  description = "Deprecated, use `management_permissions_boundary_policy` and `member_permissions_boundary_policy`. Sets both to the same value. Name of a customer managed IAM policy, with an optional path (`Name`, `team/Name` or `/team/Name`), or the ARN of an AWS managed policy (`arn:aws:iam::aws:policy/Name`). Do not combine with `permissions_boundary_arn`, `management_permissions_boundary_policy` or `member_permissions_boundary_policy`."
  type        = string
  default     = null

  validation {
    condition     = var.permissions_boundary_policy == null || can(regex("^/?([A-Za-z0-9+=,.@_-]+/)*[A-Za-z0-9+=,.@_-]{1,128}$", var.permissions_boundary_policy)) || can(regex("^arn:aws(-cn|-us-gov)?:iam::aws:policy/([A-Za-z0-9+=,.@_-]+/)*[A-Za-z0-9+=,.@_-]{1,128}$", var.permissions_boundary_policy))
    error_message = "permissions_boundary_policy must be a customer managed policy name with an optional path, such as Name, team/Name or /team/Name, or the ARN of an AWS managed policy, such as arn:aws:iam::aws:policy/Name. An ARN with an account ID is not accepted."
  }
}

variable "tags" {
  description = "AWS tags for the role, policies and StackSet."
  type        = map(string)
  default     = {}
  nullable    = false
}
