variable "project_url" {
  description = "URL of the GitLab project that deploys this module (GitLab's CI_PROJECT_URL). Used for the Project URL default tag."
  type        = string
  nullable    = false
}

variable "automation_role_name" {
  description = "Role the root AWS provider assumes in Reifnir-Root: ReifnirDeliveryAutomationAdmin to plan and apply (main branch, and local runs), or ReifnirDeliveryAutomationReadOnly to plan from any other branch."
  type        = string
  nullable    = false

  validation {
    condition     = contains(["ReifnirDeliveryAutomationAdmin", "ReifnirDeliveryAutomationReadOnly"], var.automation_role_name)
    error_message = "automation_role_name must be ReifnirDeliveryAutomationAdmin or ReifnirDeliveryAutomationReadOnly."
  }
}

variable "gitlab_token" {
  description = "GitLab token with api scope and Owner of reifnir-public-projects and reifnir-private-projects, for managing their CI/CD variables."
  type        = string
  nullable    = false
  sensitive   = true
  ephemeral   = true
}
