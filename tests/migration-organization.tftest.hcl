mock_provider "aws" {
  mock_resource "aws_iam_policy" {
    defaults = {
      arn = "arn:aws:iam::111111111111:policy/mock"
    }
  }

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

run "legacy_organization_module_state" {
  command   = apply
  state_key = "legacy-organization"

  module {
    source = "./tests/fixtures/legacy-organization"
  }

  variables {
    role_name          = "ActSecurityRole-5a7e2c1d-3b4f-4a6e-8c9d-0e1f2a3b4c5d"
    deployment_targets = "r-ab12"
    stack_set_name     = "ActSecurity-Connector-5a7e2c1d-3b4f-4a6e-8c9d-0e1f2a3b4c5d"
  }
}

run "adopts_the_legacy_organization_state_without_replacing_anything" {
  command   = plan
  state_key = "legacy-organization"

  module {
    source = "./modules/organization"
  }

  variables {
    deployment_id     = "5a7e2c1d-3b4f-4a6e-8c9d-0e1f2a3b4c5d"
    role_name         = "ActSecurityRole-5a7e2c1d-3b4f-4a6e-8c9d-0e1f2a3b4c5d"
    external_id       = "act-external-id"
    act_principal_arn = "arn:aws:iam::222222222222:role/act-principal"
    root_id           = "r-ab12"
    permission_groups = { kubernetes = {}, cloudtrail_logs = {}, ai_services = {} }
  }

  assert {
    condition     = module.role.role_arn == run.legacy_organization_module_state.role_arn
    error_message = "The management account role keeps its state."
  }

  assert {
    condition     = aws_cloudformation_stack_set.members.id == run.legacy_organization_module_state.stack_set_id
    error_message = "The stack set keeps its state."
  }

  assert {
    condition     = aws_cloudformation_stack_set_instance.root[0].id == run.legacy_organization_module_state.stack_set_instance_id
    error_message = "The root stack set instance keeps its state."
  }
}
