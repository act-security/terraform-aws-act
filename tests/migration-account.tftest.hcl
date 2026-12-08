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
}

run "legacy_account_module_state" {
  command   = apply
  state_key = "legacy-account"

  module {
    source = "./tests/fixtures/legacy-account"
  }

  variables {
    role_name = "ActSecurityRole-5a7e2c1d-3b4f-4a6e-8c9d-0e1f2a3b4c5d"
  }
}

run "adopts_the_legacy_account_state_without_replacing_anything" {
  command   = plan
  state_key = "legacy-account"

  variables {
    role_name         = "ActSecurityRole-5a7e2c1d-3b4f-4a6e-8c9d-0e1f2a3b4c5d"
    external_id       = "act-external-id"
    act_principal_arn = "arn:aws:iam::222222222222:role/act-principal"
    permission_groups = { kubernetes = {}, cloudtrail_logs = {}, ai_services = {} }
  }

  assert {
    condition     = aws_iam_role.act.id == run.legacy_account_module_state.role_id
    error_message = "The role keeps its state."
  }

  assert {
    condition = (
      aws_iam_role_policy_attachment.managed["arn:aws:iam::aws:policy/SecurityAudit"].id == run.legacy_account_module_state.attachment_ids.audit
      && aws_iam_role_policy_attachment.managed["arn:aws:iam::aws:policy/job-function/ViewOnlyAccess"].id == run.legacy_account_module_state.attachment_ids.view_only
    )
    error_message = "The AWS managed policy attachments keep their state."
  }

  assert {
    condition = (
      aws_iam_policy.core["CustomPolicy1"].id == run.legacy_account_module_state.policy_ids.custom_1
      && aws_iam_policy.core["CustomPolicy2"].id == run.legacy_account_module_state.policy_ids.custom_2
      && aws_iam_role_policy_attachment.core["CustomPolicy1"].id == run.legacy_account_module_state.attachment_ids.custom_1
      && aws_iam_role_policy_attachment.core["CustomPolicy2"].id == run.legacy_account_module_state.attachment_ids.custom_2
    )
    error_message = "The two core policies and their attachments keep their state."
  }

  assert {
    condition = (
      aws_iam_policy.group["EksClusterAccess"].id == run.legacy_account_module_state.policy_ids.kubernetes
      && aws_iam_policy.group["CloudTrailLogs"].id == run.legacy_account_module_state.policy_ids.cloudtrail
      && aws_iam_policy.group["AiServices"].id == run.legacy_account_module_state.policy_ids.ai
      && aws_iam_role_policy_attachment.group["EksClusterAccess"].id == run.legacy_account_module_state.attachment_ids.kubernetes
      && aws_iam_role_policy_attachment.group["CloudTrailLogs"].id == run.legacy_account_module_state.attachment_ids.cloudtrail
      && aws_iam_role_policy_attachment.group["AiServices"].id == run.legacy_account_module_state.attachment_ids.ai
    )
    error_message = "The permission group policies and their attachments keep their state."
  }
}
