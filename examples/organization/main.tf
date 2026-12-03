provider "aws" {
  region = var.region
}

module "act" {
  source = "../../modules/organization"

  deployment_id                          = var.deployment_id
  role_name                              = var.role_name
  external_id                            = var.external_id
  act_principal_arn                      = var.act_principal_arn
  management_permissions_boundary_policy = var.management_permissions_boundary_policy
  member_permissions_boundary_policy     = var.member_permissions_boundary_policy
}
