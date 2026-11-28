output "root_admin_role_arn" {
  description = "ARN of ReifnirDeliveryAutomationAdmin in Reifnir-Root."
  value       = aws_cloudformation_stack.root.outputs["AdminRoleArn"]
}

output "root_readonly_role_arn" {
  description = "ARN of ReifnirDeliveryAutomationReadOnly in Reifnir-Root."
  value       = aws_cloudformation_stack.root.outputs["ReadOnlyRoleArn"]
}

output "delivery_admin_pipeline_role_arn" {
  description = "The main-branch GitLab pipeline role allowed to assume ReifnirDeliveryAutomationAdmin (Identity Center AWSAdministratorAccess users in Reifnir-Delivery may too)."
  value       = "arn:aws:iam::${var.delivery_account_id}:role/${local.delivery_admin_pipeline_role_name}"
}

output "delivery_readonly_pipeline_role_arn" {
  description = "The any-branch GitLab pipeline role, the only principal allowed to assume ReifnirDeliveryAutomationReadOnly."
  value       = "arn:aws:iam::${var.delivery_account_id}:role/${local.delivery_readonly_pipeline_role_name}"
}
