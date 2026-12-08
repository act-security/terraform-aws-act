variable "role_name" {
  type = string
}

variable "deployment_targets" {
  type = string
}

variable "stack_set_name" {
  type = string
}

locals {
  document = jsonencode({ Version = "2012-10-17", Statement = [] })
}

resource "aws_iam_role" "act_security_role" {
  name               = var.role_name
  assume_role_policy = local.document
}

resource "aws_iam_role_policy_attachment" "act_security_audit" {
  role       = aws_iam_role.act_security_role.name
  policy_arn = "arn:aws:iam::aws:policy/SecurityAudit"
}

resource "aws_iam_role_policy_attachment" "act_security_view_only" {
  role       = aws_iam_role.act_security_role.name
  policy_arn = "arn:aws:iam::aws:policy/job-function/ViewOnlyAccess"
}

resource "aws_iam_policy" "act_security_custom_policy_1" {
  name   = "${var.role_name}-CustomPolicy1"
  policy = local.document
}

resource "aws_iam_policy" "act_security_custom_policy_2" {
  name   = "${var.role_name}-CustomPolicy2"
  policy = local.document
}

resource "aws_iam_role_policy_attachment" "act_security_custom_1" {
  role       = aws_iam_role.act_security_role.name
  policy_arn = aws_iam_policy.act_security_custom_policy_1.arn
}

resource "aws_iam_role_policy_attachment" "act_security_custom_2" {
  role       = aws_iam_role.act_security_role.name
  policy_arn = aws_iam_policy.act_security_custom_policy_2.arn
}

resource "aws_iam_policy" "act_security_eks_cluster_access" {
  count  = 1
  name   = "${var.role_name}-EksClusterAccess"
  policy = local.document
}

resource "aws_iam_role_policy_attachment" "act_security_eks_cluster_access" {
  count      = 1
  role       = aws_iam_role.act_security_role.name
  policy_arn = aws_iam_policy.act_security_eks_cluster_access[0].arn
}

resource "aws_iam_policy" "act_security_cloudtrail_logs" {
  count  = 1
  name   = "${var.role_name}-CloudTrailLogs"
  policy = local.document
}

resource "aws_iam_role_policy_attachment" "act_security_cloudtrail_logs" {
  count      = 1
  role       = aws_iam_role.act_security_role.name
  policy_arn = aws_iam_policy.act_security_cloudtrail_logs[0].arn
}

resource "aws_iam_policy" "act_security_ai_services" {
  count  = 1
  name   = "${var.role_name}-AiServices"
  policy = local.document
}

resource "aws_iam_role_policy_attachment" "act_security_ai_services" {
  count      = 1
  role       = aws_iam_role.act_security_role.name
  policy_arn = aws_iam_policy.act_security_ai_services[0].arn
}

output "role_arn" {
  value = aws_iam_role.act_security_role.arn
}

output "role_id" {
  value = aws_iam_role.act_security_role.id
}

output "attachment_ids" {
  value = {
    audit      = aws_iam_role_policy_attachment.act_security_audit.id
    view_only  = aws_iam_role_policy_attachment.act_security_view_only.id
    custom_1   = aws_iam_role_policy_attachment.act_security_custom_1.id
    custom_2   = aws_iam_role_policy_attachment.act_security_custom_2.id
    kubernetes = aws_iam_role_policy_attachment.act_security_eks_cluster_access[0].id
    cloudtrail = aws_iam_role_policy_attachment.act_security_cloudtrail_logs[0].id
    ai         = aws_iam_role_policy_attachment.act_security_ai_services[0].id
  }
}

output "policy_ids" {
  value = {
    custom_1   = aws_iam_policy.act_security_custom_policy_1.id
    custom_2   = aws_iam_policy.act_security_custom_policy_2.id
    kubernetes = aws_iam_policy.act_security_eks_cluster_access[0].id
    cloudtrail = aws_iam_policy.act_security_cloudtrail_logs[0].id
    ai         = aws_iam_policy.act_security_ai_services[0].id
  }
}

resource "aws_cloudformation_stack_set" "act_org_connector_stackset" {
  name             = var.stack_set_name
  permission_model = "SERVICE_MANAGED"
  template_url     = "https://example.invalid/aws-cf-connector-account-stack.yaml"
  capabilities     = ["CAPABILITY_NAMED_IAM"]

  auto_deployment {
    enabled                          = true
    retain_stacks_on_account_removal = false
  }
}

resource "aws_cloudformation_stack_set_instance" "act_security_stackset_instances" {
  account_id                = null
  stack_set_instance_region = "us-east-1"
  stack_set_name            = aws_cloudformation_stack_set.act_org_connector_stackset.name

  deployment_targets {
    organizational_unit_ids = split(" ", var.deployment_targets)
  }
}

output "stack_set_id" {
  value = aws_cloudformation_stack_set.act_org_connector_stackset.id
}

output "stack_set_instance_id" {
  value = aws_cloudformation_stack_set_instance.act_security_stackset_instances.id
}
