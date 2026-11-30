locals {
  default_tags = {
    "Application" = "aws-organization"
    "Environment" = "prod"
    "Managed By"  = "Terraform - DO NOT ALTER MANUALLY"
    "Project URL" = var.project_url
  }
}

# Whatever credentials Terraform starts with must be in Reifnir-Delivery: the delivery
# profile locally, or a Delivery GitLab pipeline role in CI. This provider uses them
# as they are, for the organization lookup (Delivery can list the organization's
# accounts) and for the state backend.
provider "aws" {
  region = "us-east-1"

  default_tags {
    tags = local.default_tags
  }
}

# Reifnir-Root (the management account), as var.automation_role_name: StackSets with
# service-managed permissions can only be administered from there. The management
# account's ID comes from the organization lookup through the default provider.
provider "aws" {
  alias  = "root"
  region = "us-east-1"

  assume_role {
    role_arn     = "arn:aws:iam::${data.aws_organizations_organization.this.master_account_id}:role/${var.automation_role_name}"
    session_name = "org-build-out"
  }

  default_tags {
    tags = local.default_tags
  }
}

provider "gitlab" {
  token = var.gitlab_token
}
