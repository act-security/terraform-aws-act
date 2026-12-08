moved {
  from = aws_iam_role.act_security_role
  to   = module.role.aws_iam_role.act_security_role
}

moved {
  from = aws_iam_role_policy_attachment.act_security_audit
  to   = module.role.aws_iam_role_policy_attachment.act_security_audit
}

moved {
  from = aws_iam_role_policy_attachment.act_security_view_only
  to   = module.role.aws_iam_role_policy_attachment.act_security_view_only
}

moved {
  from = aws_iam_policy.act_security_custom_policy_1
  to   = module.role.aws_iam_policy.act_security_custom_policy_1
}

moved {
  from = aws_iam_role_policy_attachment.act_security_custom_1
  to   = module.role.aws_iam_role_policy_attachment.act_security_custom_1
}

moved {
  from = aws_iam_policy.act_security_custom_policy_2
  to   = module.role.aws_iam_policy.act_security_custom_policy_2
}

moved {
  from = aws_iam_role_policy_attachment.act_security_custom_2
  to   = module.role.aws_iam_role_policy_attachment.act_security_custom_2
}

moved {
  from = aws_iam_policy.act_security_eks_cluster_access[0]
  to   = module.role.aws_iam_policy.act_security_eks_cluster_access[0]
}

moved {
  from = aws_iam_role_policy_attachment.act_security_eks_cluster_access[0]
  to   = module.role.aws_iam_role_policy_attachment.act_security_eks_cluster_access[0]
}

moved {
  from = aws_iam_policy.act_security_cloudtrail_logs[0]
  to   = module.role.aws_iam_policy.act_security_cloudtrail_logs[0]
}

moved {
  from = aws_iam_role_policy_attachment.act_security_cloudtrail_logs[0]
  to   = module.role.aws_iam_role_policy_attachment.act_security_cloudtrail_logs[0]
}

moved {
  from = aws_iam_policy.act_security_ai_services[0]
  to   = module.role.aws_iam_policy.act_security_ai_services[0]
}

moved {
  from = aws_iam_role_policy_attachment.act_security_ai_services[0]
  to   = module.role.aws_iam_role_policy_attachment.act_security_ai_services[0]
}

moved {
  from = aws_cloudformation_stack_set.act_org_connector_stackset
  to   = aws_cloudformation_stack_set.members
}

moved {
  from = aws_cloudformation_stack_set_instance.act_security_stackset_instances
  to   = aws_cloudformation_stack_set_instance.root[0]
}
