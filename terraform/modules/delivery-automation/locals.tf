locals {
  # GitLab pipelines exchange their OIDC ID token for one of these in Reifnir-Delivery
  # (pipeline-roles.tf). The branch decides which: main gets the admin one, every other
  # ref gets the read-only one.
  admin_pipeline_role_name    = "ReifnirGitLabPipeline"
  readonly_pipeline_role_name = "ReifnirGitLabPipelineReadOnly"

  # Each pipeline role can assume only its own tier of these, in any account in the
  # organization (automation-roles.tf).
  admin_role_name    = "ReifnirDeliveryAutomationAdmin"
  readonly_role_name = "ReifnirDeliveryAutomationReadOnly"
}
