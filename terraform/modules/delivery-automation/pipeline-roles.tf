# The GitLab OIDC identity provider and the two GitLab pipeline roles in
# Reifnir-Delivery, defined in pipeline-roles.yaml. Every pipeline that reaches an
# account through Delivery starts here.
#
# Deployed from Reifnir-Root as a service-managed StackSet whose single instance is
# narrowed to the Delivery account, so this project's existing Root pipeline roles can
# manage it without any credentials in Delivery.

# Every project under each of these groups (recursively through subgroups) is trusted.
# The same groups are trusted by ReifnirAutomation* in Reifnir-Root
# (reifnir-public-projects/iac/aws-automation-identity).
data "gitlab_group" "trusted" {
  for_each  = toset(["reifnir-private-projects", "reifnir-public-projects"])
  full_path = each.value
}

# Excludes archived projects (they can't run pipelines) and projects merely shared into
# the group (with_shared would extend trust to foreign projects). 100 per group is
# plenty for now; past that, the trust model needs another look anyway.
data "gitlab_projects" "trusted" {
  for_each          = data.gitlab_group.trusted
  group_id          = each.value.group_id
  include_subgroups = true
  with_shared       = false
  archived          = false
  per_page          = 100
}

locals {
  # Sorted so the trust policies are stable regardless of API ordering.
  trusted_project_ids = sort(distinct(flatten([
    for group in data.gitlab_projects.trusted : [for project in group.projects : tostring(project.id)]
  ])))

  # Checked per group, so a token that lost access to one group can't silently drop
  # that group's projects from trust.
  empty_trusted_groups = sort([
    for path, group in data.gitlab_projects.trusted : path if length(group.projects) == 0
  ])

  # See pipeline-roles.yaml for why matching sub per group is enough.
  admin_pipeline_subs    = sort([for path in keys(data.gitlab_group.trusted) : "project_path:${path}/*:ref_type:branch:ref:main"])
  readonly_pipeline_subs = sort([for path in keys(data.gitlab_group.trusted) : "project_path:${path}/*"])
}

resource "aws_cloudformation_stack_set" "pipeline_roles" {
  name             = "ReifnirDeliveryGitLabPipelineRoles"
  description      = "GitLab OIDC provider, ${local.admin_pipeline_role_name} and ${local.readonly_pipeline_role_name} in Reifnir-Delivery."
  permission_model = "SERVICE_MANAGED"
  capabilities     = ["CAPABILITY_NAMED_IAM"]
  template_body    = file("${path.module}/pipeline-roles.yaml")
  parameters = {
    OrganizationId           = var.organization_id
    TrustedProjectIds        = join(",", local.trusted_project_ids)
    AdminPipelineSubs        = join(",", local.admin_pipeline_subs)
    ReadOnlyPipelineSubs     = join(",", local.readonly_pipeline_subs)
    AdminPipelineRoleName    = local.admin_pipeline_role_name
    ReadOnlyPipelineRoleName = local.readonly_pipeline_role_name
    AdminRoleName            = local.admin_role_name
    ReadOnlyRoleName         = local.readonly_role_name
  }

  # Deployed to one named account, so there's nothing to auto-deploy to new accounts.
  auto_deployment {
    enabled = false
  }

  managed_execution {
    active = true
  }

  lifecycle {
    # AWS returns an administration role ARN for service-managed StackSets even
    # though none is set, which otherwise shows as a diff on every plan.
    ignore_changes = [administration_role_arn]

    # An empty project list would render trust policies no token can satisfy; fail
    # loudly instead (likely a token or permission problem on the GitLab lookup).
    precondition {
      condition     = length(local.empty_trusted_groups) == 0
      error_message = "No projects found under GitLab group(s) '${join(", ", local.empty_trusted_groups)}'; refusing to render trust policies."
    }
  }
}

resource "aws_cloudformation_stack_set_instance" "pipeline_roles" {
  stack_set_name            = aws_cloudformation_stack_set.pipeline_roles.name
  stack_set_instance_region = "us-east-1"

  # Service-managed StackSets target OUs; the intersection with the account list
  # narrows that to Delivery wherever it sits in the organization.
  deployment_targets {
    organizational_unit_ids = [var.organization_root_id]
    accounts                = [var.delivery_account_id]
    account_filter_type     = "INTERSECTION"
  }
}
