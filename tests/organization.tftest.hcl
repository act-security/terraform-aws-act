mock_provider "aws" {
  mock_data "aws_caller_identity" {
    defaults = {
      account_id = "111111111111"
    }
  }

  mock_data "aws_partition" {
    defaults = {
      partition = "aws"
    }
  }

  mock_data "aws_region" {
    defaults = {
      region = "us-east-1"
    }
  }

  mock_data "aws_organizations_organization" {
    defaults = {
      id    = "o-abcdefghij"
      roots = [{ id = "r-ab12", arn = "", name = "Root", policy_types = [] }]
    }
  }
}

variables {
  deployment_id     = "5a7e2c1d-3b4f-4a6e-8c9d-0e1f2a3b4c5d"
  role_name         = "ActSecurityRole-5a7e2c1d-3b4f-4a6e-8c9d-0e1f2a3b4c5d"
  external_id       = "act-external-id"
  act_principal_arn = "arn:aws:iam::222222222222:role/act-principal"
}

run "covers_the_whole_organization_from_the_management_account" {
  command = plan

  module {
    source = "./modules/organization"
  }

  assert {
    condition     = output.organization_id == "o-abcdefghij"
    error_message = "The organization is the one the aws provider runs in."
  }

  assert {
    condition     = output.root_id == "r-ab12"
    error_message = "With no targets the module covers the root."
  }

  assert {
    condition     = output.organizational_unit_ids == null
    error_message = "A root target has no organizational units."
  }

  assert {
    condition     = aws_cloudformation_stack_set.members.name == "ActSecurity-Connector-5a7e2c1d-3b4f-4a6e-8c9d-0e1f2a3b4c5d"
    error_message = "Act finds the StackSet by this name."
  }

  assert {
    condition     = aws_cloudformation_stack_set.members.permission_model == "SERVICE_MANAGED" && aws_cloudformation_stack_set.members.call_as == "SELF"
    error_message = "The management account runs a service-managed StackSet as itself."
  }

  assert {
    condition     = aws_cloudformation_stack_set_instance.root[0].deployment_targets[0].account_filter_type == "NONE"
    error_message = "Nothing is filtered when no account is excluded."
  }

  assert {
    condition     = aws_cloudformation_stack_set_instance.root[0].deployment_targets[0].organizational_unit_ids == toset(["r-ab12"])
    error_message = "The StackSet must target the root."
  }

  assert {
    condition     = length(aws_cloudformation_stack_instances.units) == 0
    error_message = "A root target uses the single instance resource, which reads back stably."
  }

  assert {
    condition     = output.external_id == "act-external-id"
    error_message = "The external ID is passed through."
  }
}

run "renders_member_policies_per_account" {
  command = plan

  module {
    source = "./modules/organization"
  }

  assert {
    condition = toset(keys(jsondecode(aws_cloudformation_stack_set.members.template_body).Resources)) == toset([
      "ActSecurityRole",
      "ActSecurityCustomPolicy1",
      "ActSecurityCustomPolicy2",
      "ActSecurityEksClusterAccess",
      "ActSecurityCloudTrailLogs",
      "ActSecurityAiServices",
    ])
    error_message = "The member template must create the role and one managed policy per Act policy."
  }

  assert {
    condition     = strcontains(jsondecode(aws_cloudformation_stack_set.members.template_body).Resources.ActSecurityEksClusterAccess.Properties.PolicyDocument["Fn::Sub"], "arn:aws:iam::$${AWS::AccountId}:role/ActSecurityRole-5a7e2c1d-3b4f-4a6e-8c9d-0e1f2a3b4c5d")
    error_message = "Member policies must resolve the account in each member account."
  }

  assert {
    condition     = jsondecode(aws_cloudformation_stack_set.members.template_body).Resources.ActSecurityRole.Properties.RoleName == "ActSecurityRole-5a7e2c1d-3b4f-4a6e-8c9d-0e1f2a3b4c5d"
    error_message = "Member roles take role_name unless member_role_name is set."
  }

  assert {
    condition     = jsondecode(aws_cloudformation_stack_set.members.template_body).Resources.ActSecurityRole.Properties.AssumeRolePolicyDocument.Statement[0].Condition.StringEquals["sts:ExternalId"] == { Ref = "ExternalId" }
    error_message = "Member roles must require the external ID from the StackSet parameter."
  }

  assert {
    condition     = aws_cloudformation_stack_set.members.parameters == tomap({ ExternalId = "act-external-id", ActSecurityConnectorId = "5a7e2c1d-3b4f-4a6e-8c9d-0e1f2a3b4c5d" })
    error_message = "Act verifies the StackSet by its ExternalId and ActSecurityConnectorId parameters."
  }

  assert {
    condition     = length(aws_cloudformation_stack_set.members.template_body) <= 51200
    error_message = "The member template must fit the CloudFormation template body limit."
  }
}

run "member_roles_follow_the_permission_groups" {
  command = plan

  module {
    source = "./modules/organization"
  }

  variables {
    permission_groups = { kubernetes = {} }
  }

  assert {
    condition = toset(keys(jsondecode(aws_cloudformation_stack_set.members.template_body).Resources)) == toset([
      "ActSecurityRole",
      "ActSecurityCustomPolicy1",
      "ActSecurityCustomPolicy2",
      "ActSecurityEksClusterAccess",
    ])
    error_message = "Member roles must get only the granted groups."
  }

  assert {
    condition     = toset(keys(module.role.custom_policy_documents)) == toset(["CustomPolicy1", "CustomPolicy2", "EksClusterAccess"])
    error_message = "The role in this account must get the same groups as the member roles."
  }

  assert {
    condition     = output.disabled_capabilities == tolist(["ai_services", "cloudtrail_logs"])
    error_message = "Act must be told which capabilities are off."
  }
}

run "covers_organizational_units" {
  command = plan

  module {
    source = "./modules/organization"
  }

  variables {
    organizational_unit_ids = ["ou-ab12-11111111", "ou-ab12-22222222"]
    excluded_account_ids    = ["333333333333"]
  }

  assert {
    condition     = output.root_id == null
    error_message = "Organizational units replace the root."
  }

  assert {
    condition     = output.organizational_unit_ids == toset(["ou-ab12-11111111", "ou-ab12-22222222"])
    error_message = "The output names the targeted units."
  }

  assert {
    condition     = aws_cloudformation_stack_instances.units[0].deployment_targets[0].organizational_unit_ids == toset(["ou-ab12-11111111", "ou-ab12-22222222"])
    error_message = "The StackSet must target the units."
  }

  assert {
    condition     = aws_cloudformation_stack_instances.units[0].deployment_targets[0].account_filter_type == "DIFFERENCE"
    error_message = "Excluded accounts must be filtered out of the StackSet."
  }

  assert {
    condition     = output.excluded_account_ids == toset(["333333333333"])
    error_message = "Excluded accounts are passed through."
  }
}

run "skips_the_delegated_admin_account" {
  command = plan

  module {
    source = "./modules/organization"
  }

  variables {
    call_as                 = "DELEGATED_ADMIN"
    organizational_unit_ids = ["ou-ab12-11111111"]
    excluded_account_ids    = ["333333333333"]
  }

  assert {
    condition     = aws_cloudformation_stack_set.members.call_as == "DELEGATED_ADMIN" && aws_cloudformation_stack_instances.units[0].call_as == "DELEGATED_ADMIN"
    error_message = "A delegated administrator calls the StackSet as one."
  }

  assert {
    condition     = aws_cloudformation_stack_instances.units[0].deployment_targets[0].accounts == toset(["111111111111", "333333333333"])
    error_message = "The StackSet must skip excluded accounts and the delegated administrator, whose role the module creates directly."
  }

  assert {
    condition     = output.excluded_account_ids == toset(["333333333333"])
    error_message = "Act keeps scanning the delegated administrator account."
  }
}

run "refuses_root_and_units_together" {
  command = plan

  module {
    source = "./modules/organization"
  }

  variables {
    root_id                 = "r-ab12"
    organizational_unit_ids = ["ou-ab12-11111111"]
  }

  expect_failures = [aws_cloudformation_stack_set.members]
}

run "needs_targets_where_roots_are_hidden" {
  command = plan

  module {
    source = "./modules/organization"
  }

  override_data {
    target = data.aws_organizations_organization.this
    values = {
      id    = "o-abcdefghij"
      roots = []
    }
  }

  variables {
    call_as = "DELEGATED_ADMIN"
  }

  expect_failures = [aws_cloudformation_stack_set.members]
}

run "adds_no_boundary_by_default" {
  command = plan

  module {
    source = "./modules/organization"
  }

  assert {
    condition     = output.permissions_boundary_arn == null
    error_message = "No boundary is set on the management role unless asked for."
  }

  assert {
    condition     = !strcontains(aws_cloudformation_stack_set.members.template_body, "PermissionsBoundary")
    error_message = "The member template must not mention a boundary unless asked for."
  }
}

run "caps_the_management_and_member_roles_with_a_pathed_policy_name" {
  command = plan

  module {
    source = "./modules/organization"
  }

  variables {
    permissions_boundary_policy = "guardrails/ActBoundary"
  }

  assert {
    condition     = output.permissions_boundary_arn == "arn:aws:iam::111111111111:policy/guardrails/ActBoundary"
    error_message = "The management role takes the boundary from its own account."
  }

  assert {
    condition     = jsondecode(aws_cloudformation_stack_set.members.template_body).Resources.ActSecurityRole.Properties.PermissionsBoundary == { "Fn::Sub" = "arn:$${AWS::Partition}:iam::$${AWS::AccountId}:policy/guardrails/ActBoundary" }
    error_message = "Member roles take the boundary from their own account."
  }
}

run "caps_the_roles_with_a_plain_policy_name" {
  command = plan

  module {
    source = "./modules/organization"
  }

  variables {
    permissions_boundary_policy = "ActBoundary"
  }

  assert {
    condition     = output.permissions_boundary_arn == "arn:aws:iam::111111111111:policy/ActBoundary"
    error_message = "The management role takes a plain policy name."
  }

  assert {
    condition     = jsondecode(aws_cloudformation_stack_set.members.template_body).Resources.ActSecurityRole.Properties.PermissionsBoundary == { "Fn::Sub" = "arn:$${AWS::Partition}:iam::$${AWS::AccountId}:policy/ActBoundary" }
    error_message = "Member roles take a plain policy name."
  }
}

run "keeps_the_boundary_arn_on_the_management_role_only" {
  command = plan

  module {
    source = "./modules/organization"
  }

  variables {
    permissions_boundary_arn = "arn:aws:iam::111111111111:policy/LegacyBoundary"
  }

  assert {
    condition     = output.permissions_boundary_arn == "arn:aws:iam::111111111111:policy/LegacyBoundary"
    error_message = "permissions_boundary_arn must keep working on the management role."
  }

  assert {
    condition     = !strcontains(aws_cloudformation_stack_set.members.template_body, "PermissionsBoundary")
    error_message = "permissions_boundary_arn must keep leaving member roles without a boundary."
  }
}

run "caps_the_roles_with_an_aws_managed_policy_arn" {
  command = plan

  module {
    source = "./modules/organization"
  }

  variables {
    permissions_boundary_policy = "arn:aws:iam::aws:policy/PowerUserAccess"
  }

  assert {
    condition     = output.permissions_boundary_arn == "arn:aws:iam::aws:policy/PowerUserAccess"
    error_message = "The management role takes an AWS managed policy ARN as given."
  }

  assert {
    condition     = jsondecode(aws_cloudformation_stack_set.members.template_body).Resources.ActSecurityRole.Properties.PermissionsBoundary == "arn:aws:iam::aws:policy/PowerUserAccess"
    error_message = "Member roles take an AWS managed policy ARN as a plain string."
  }
}

run "caps_the_roles_with_a_leading_slash_path" {
  command = plan

  module {
    source = "./modules/organization"
  }

  variables {
    permissions_boundary_policy = "/guardrails/ActBoundary"
  }

  assert {
    condition     = output.permissions_boundary_arn == "arn:aws:iam::111111111111:policy/guardrails/ActBoundary"
    error_message = "A leading slash must not double the slash in the management role ARN."
  }

  assert {
    condition     = jsondecode(aws_cloudformation_stack_set.members.template_body).Resources.ActSecurityRole.Properties.PermissionsBoundary == { "Fn::Sub" = "arn:$${AWS::Partition}:iam::$${AWS::AccountId}:policy/guardrails/ActBoundary" }
    error_message = "A leading slash must not double the slash in the member role ARN."
  }
}

run "refuses_a_customer_managed_arn_as_policy_name" {
  command = plan

  module {
    source = "./modules/organization"
  }

  variables {
    permissions_boundary_policy = "arn:aws:iam::111111111111:policy/ActBoundary"
  }

  expect_failures = [var.permissions_boundary_policy]
}

run "caps_only_the_management_role" {
  command = plan

  module {
    source = "./modules/organization"
  }

  variables {
    management_permissions_boundary_policy = "guardrails/ActBoundary"
  }

  assert {
    condition     = output.permissions_boundary_arn == "arn:aws:iam::111111111111:policy/guardrails/ActBoundary"
    error_message = "The management role takes the management boundary."
  }

  assert {
    condition     = output.member_permissions_boundary_policy == null
    error_message = "Member roles must have no boundary output."
  }

  assert {
    condition     = !strcontains(aws_cloudformation_stack_set.members.template_body, "PermissionsBoundary")
    error_message = "Member roles must have no boundary."
  }
}

run "caps_only_the_member_roles" {
  command = plan

  module {
    source = "./modules/organization"
  }

  variables {
    member_permissions_boundary_policy = "MemberBoundary"
  }

  assert {
    condition     = output.permissions_boundary_arn == null
    error_message = "The management role must have no boundary."
  }

  assert {
    condition     = output.member_permissions_boundary_policy == "MemberBoundary"
    error_message = "The member boundary output carries the member value."
  }

  assert {
    condition     = jsondecode(aws_cloudformation_stack_set.members.template_body).Resources.ActSecurityRole.Properties.PermissionsBoundary == { "Fn::Sub" = "arn:$${AWS::Partition}:iam::$${AWS::AccountId}:policy/MemberBoundary" }
    error_message = "Member roles take the member boundary."
  }
}

run "caps_the_management_and_member_roles_with_different_policies" {
  command = plan

  module {
    source = "./modules/organization"
  }

  variables {
    management_permissions_boundary_policy = "ManagementBoundary"
    member_permissions_boundary_policy     = "arn:aws:iam::aws:policy/PowerUserAccess"
  }

  assert {
    condition     = output.permissions_boundary_arn == "arn:aws:iam::111111111111:policy/ManagementBoundary"
    error_message = "The management role takes the management value."
  }

  assert {
    condition     = jsondecode(aws_cloudformation_stack_set.members.template_body).Resources.ActSecurityRole.Properties.PermissionsBoundary == "arn:aws:iam::aws:policy/PowerUserAccess"
    error_message = "Member roles take the member value."
  }
}

run "refuses_the_old_policy_together_with_a_new_value" {
  command = plan

  module {
    source = "./modules/organization"
  }

  variables {
    permissions_boundary_policy        = "ActBoundary"
    member_permissions_boundary_policy = "MemberBoundary"
  }

  expect_failures = [aws_cloudformation_stack_set.members]
}

run "refuses_the_old_arn_together_with_a_new_value" {
  command = plan

  module {
    source = "./modules/organization"
  }

  variables {
    permissions_boundary_arn           = "arn:aws:iam::111111111111:policy/LegacyBoundary"
    member_permissions_boundary_policy = "MemberBoundary"
  }

  expect_failures = [aws_cloudformation_stack_set.members]
}
