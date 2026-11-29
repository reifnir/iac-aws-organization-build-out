# Runs as Reifnir-Root (the management account): StackSets with service-managed
# permissions can only be administered from there. The management account's ID comes
# from the organization lookup through the default provider.
provider "aws" {
  region = "us-east-1"
  alias  = "root"

  assume_role {
    role_arn = "arn:aws:iam::${data.aws_organizations_organization.this.master_account_id}:role/ReifnirDeliveryAutomationAdmin"
  }

  default_tags {
    tags = {
      "Application" = "aws-organization"
      "Environment" = "prod"
      "Managed By"  = "Terraform - DO NOT ALTER MANUALLY"
      "Project URL" = var.project_url
    }
  }
}

provider "aws" {
  # Default provider in Reifnir-Delivery, just for org lookup
}

provider "gitlab" {
  token = var.gitlab_token
}
