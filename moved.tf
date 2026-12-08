moved {
  from = aws_iam_role.act_security_role
  to   = aws_iam_role.act
}

moved {
  from = aws_iam_role_policy_attachment.act_security_audit
  to   = aws_iam_role_policy_attachment.managed["arn:aws:iam::aws:policy/SecurityAudit"]
}

moved {
  from = aws_iam_role_policy_attachment.act_security_view_only
  to   = aws_iam_role_policy_attachment.managed["arn:aws:iam::aws:policy/job-function/ViewOnlyAccess"]
}

moved {
  from = aws_iam_policy.act_security_custom_policy_1
  to   = aws_iam_policy.core["CustomPolicy1"]
}

moved {
  from = aws_iam_role_policy_attachment.act_security_custom_1
  to   = aws_iam_role_policy_attachment.core["CustomPolicy1"]
}

moved {
  from = aws_iam_policy.act_security_custom_policy_2
  to   = aws_iam_policy.core["CustomPolicy2"]
}

moved {
  from = aws_iam_role_policy_attachment.act_security_custom_2
  to   = aws_iam_role_policy_attachment.core["CustomPolicy2"]
}

moved {
  from = aws_iam_policy.act_security_eks_cluster_access[0]
  to   = aws_iam_policy.group["EksClusterAccess"]
}

moved {
  from = aws_iam_role_policy_attachment.act_security_eks_cluster_access[0]
  to   = aws_iam_role_policy_attachment.group["EksClusterAccess"]
}

moved {
  from = aws_iam_policy.act_security_cloudtrail_logs[0]
  to   = aws_iam_policy.group["CloudTrailLogs"]
}

moved {
  from = aws_iam_role_policy_attachment.act_security_cloudtrail_logs[0]
  to   = aws_iam_role_policy_attachment.group["CloudTrailLogs"]
}

moved {
  from = aws_iam_policy.act_security_ai_services[0]
  to   = aws_iam_policy.group["AiServices"]
}

moved {
  from = aws_iam_role_policy_attachment.act_security_ai_services[0]
  to   = aws_iam_role_policy_attachment.group["AiServices"]
}
