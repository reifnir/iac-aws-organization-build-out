output "root_delivery_automation_admin_role_arn" {
  description = "ARN of ReifnirDeliveryAutomationAdmin in Reifnir-Root."
  value       = module.delivery_automation.root_admin_role_arn
}

output "root_delivery_automation_readonly_role_arn" {
  description = "ARN of ReifnirDeliveryAutomationReadOnly in Reifnir-Root."
  value       = module.delivery_automation.root_readonly_role_arn
}

output "delivery_admin_pipeline_role_arn" {
  description = "The only pipeline role allowed to assume ReifnirDeliveryAutomationAdmin (main branch)."
  value       = module.delivery_automation.delivery_admin_pipeline_role_arn
}

output "delivery_readonly_pipeline_role_arn" {
  description = "The only role allowed to assume ReifnirDeliveryAutomationReadOnly (any branch)."
  value       = module.delivery_automation.delivery_readonly_pipeline_role_arn
}
