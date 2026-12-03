provider "aws" {
  region = var.region
}

module "act" {
  source = "../../modules/organization"

  deployment_id                          = var.deployment_id
  role_name                              = var.role_name
  external_id                            = var.external_id
  management_permissions_boundary_policy = var.management_permissions_boundary_policy
  member_permissions_boundary_policy     = var.member_permissions_boundary_policy
  act_principal_arn                      = var.act_principal_arn
  call_as                                = "DELEGATED_ADMIN"
  organizational_unit_ids                = var.organizational_unit_ids
}
