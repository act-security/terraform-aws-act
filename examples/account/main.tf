provider "aws" {
  region = var.region
}

module "act" {
  source = "../.."

  role_name                   = var.role_name
  external_id                 = var.external_id
  act_principal_arn           = var.act_principal_arn
  permissions_boundary_policy = var.permissions_boundary_policy
  permission_groups           = var.permission_groups
}
