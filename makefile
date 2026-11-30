# Local equivalents of the pipeline's init and plan steps.
#
# AWS access always starts from the delivery profile (aws sso login --profile delivery),
# where the state lives. Terraform then assumes ReifnirDeliveryAutomationAdmin in
# Reifnir-Root (terraform/providers.tf), which Identity Center AWSAdministratorAccess
# users in Reifnir-Delivery may assume.
#
# Set TF_VAR_gitlab_token for plan (CI passes $GITLAB_AUTOMATION_TOKEN).

export AWS_PROFILE := delivery

TERRAFORM_STATE_REGION := us-east-1
TERRAFORM_STATE_BUCKET := reifnir-delivery-terraform-state-primary
TERRAFORM_STATE_KEY    := reifnir-public-projects/iac/aws-organization/org-build-out/terraform.tfstate

export TF_VAR_project_url := https://gitlab.com/reifnir-public-projects/iac/aws-organization/org-build-out
# Your delivery profile (AWSAdministratorAccess) may assume only the admin role.
export TF_VAR_automation_role_name := ReifnirDeliveryAutomationAdmin

init:
	terraform -chdir=./terraform init \
		-backend-config="region=$(TERRAFORM_STATE_REGION)" \
		-backend-config="bucket=$(TERRAFORM_STATE_BUCKET)" \
		-backend-config="key=$(TERRAFORM_STATE_KEY)"

plan:
	terraform -chdir=./terraform plan -out=tfplan

.PHONY: init plan
