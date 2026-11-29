# ReifnirDeliveryAutomationAdmin and ReifnirDeliveryAutomationReadOnly in every account
# in the organization. Both are defined in automation-roles.yaml.
#
# - Admin (AdministratorAccess): assumable only by Delivery's main-branch GitLab
#   pipeline role, and by Identity Center users signed in to Reifnir-Delivery with
#   AWSAdministratorAccess.
# - ReadOnly (ReadOnlyAccess): assumable only by Delivery's any-branch GitLab pipeline
#   role.
#
# - Reifnir-Root gets them from a plain CloudFormation stack, because StackSets never
#   deploy to the management account. The provider must be Reifnir-Root's.
# - Every other account gets them from a service-managed StackSet targeting the
#   organization root, with auto-deployment, so new accounts get them on arrival and
#   accounts that leave lose them.

locals {
  # The roles GitLab pipelines assume in Reifnir-Delivery with their OIDC ID token. They
  # aren't managed here; this only needs their names to trust them. The admin one is
  # for main-branch pipelines, the read-only one for any branch.
  admin_pipeline_role_name    = "ReifnirGitLabPipelineAdmin"
  readonly_pipeline_role_name = "ReifnirGitLabPipelineReadOnly"

  admin_role_name    = "ReifnirDeliveryAutomationAdmin"
  readonly_role_name = "ReifnirDeliveryAutomationReadOnly"

  # The Identity Center permission set whose users in Reifnir-Delivery may also assume
  # the admin role, for hands-on work and break-fix outside a pipeline.
  delivery_admin_permission_set_name = "AWSAdministratorAccess"

  stack_name = "ReifnirDeliveryAutomationRoles"
  template   = file("${path.module}/automation-roles.yaml")
  template_parameters = {
    DeliveryAccountId                = var.delivery_account_id
    DeliveryAdminPipelineRoleName    = local.admin_pipeline_role_name
    DeliveryReadOnlyPipelineRoleName = local.readonly_pipeline_role_name
    DeliveryAdminPermissionSetName   = local.delivery_admin_permission_set_name
    AdminRoleName                    = local.admin_role_name
    ReadOnlyRoleName                 = local.readonly_role_name
  }
}

resource "aws_cloudformation_stack" "root" {
  #checkov:skip=CKV_AWS_124:Automation falls down immediately when these roles aren't deployed, so a failed stack can't go unnoticed. No SNS notifications needed.
  name          = local.stack_name
  template_body = local.template
  parameters    = local.template_parameters
  capabilities  = ["CAPABILITY_NAMED_IAM"]
}

resource "aws_cloudformation_stack_set" "member_accounts" {
  name             = local.stack_name
  description      = "${local.admin_role_name} and ${local.readonly_role_name} in every member account."
  permission_model = "SERVICE_MANAGED"
  capabilities     = ["CAPABILITY_NAMED_IAM"]
  template_body    = local.template
  parameters       = local.template_parameters

  auto_deployment {
    enabled                          = true
    retain_stacks_on_account_removal = false
  }

  managed_execution {
    active = true
  }

  lifecycle {
    # AWS returns an administration role ARN for service-managed StackSets even
    # though none is set, which otherwise shows as a diff on every plan.
    ignore_changes = [administration_role_arn]
  }
}

resource "aws_cloudformation_stack_set_instance" "organization_root" {
  stack_set_name            = aws_cloudformation_stack_set.member_accounts.name
  stack_set_instance_region = "us-east-1"

  deployment_targets {
    organizational_unit_ids = [var.organization_root_id]
  }
}
