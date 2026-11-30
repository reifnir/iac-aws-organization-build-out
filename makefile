# Local equivalents of the init, plan and apply steps in .gitlab-ci.yml:
#
#   make plan
#   make apply    # plans again and asks before applying
#
# AWS access always starts from the delivery profile (aws sso login --profile delivery),
# where the state lives. Terraform then assumes ReifnirDeliveryAutomationAdmin in
# Reifnir-Root (terraform/providers.tf), which Identity Center AWSAdministratorAccess
# users in Reifnir-Delivery may assume. The GitLab token comes from .envrc
# (TF_VAR_gitlab_token; CI passes $GITLAB_AUTOMATION_TOKEN).

export AWS_PROFILE := delivery

TERRAFORM_DIR          := ./terraform
TERRAFORM_STATE_REGION := us-east-1
TERRAFORM_STATE_BUCKET := reifnir-delivery-terraform-state-primary
TERRAFORM_STATE_KEY    := reifnir-public-projects/iac/aws-organization/org-build-out/terraform.tfstate

export TF_VAR_project_url := https://gitlab.com/reifnir-public-projects/iac/aws-organization/org-build-out
# Your delivery profile (AWSAdministratorAccess) may assume only the admin role. CI
# plans merge requests with ReifnirDeliveryAutomationReadOnly instead.
export TF_VAR_automation_role_name := ReifnirDeliveryAutomationAdmin

# Each recipe runs as one shell, so values it looks up last through it.
SHELL := bash
.SHELLFLAGS := -euo pipefail -c
.ONESHELL:

.DEFAULT_GOAL := help
.PHONY: help check-aws check-env init validate plan apply

help:
	@printf '%s\n' \
	  'Usage: make <command>' \
	  '' \
	  'Commands:' \
	  '  help      Show this message (the default when no command is given)' \
	  '  init      Initialize Terraform against the state in Reifnir-Delivery' \
	  '  validate  Validate the Terraform configuration (after init)' \
	  '  plan      Init, then show what Terraform would change in Reifnir-Root' \
	  '  apply     Init, plan, and apply once you approve the plan' \
	  '' \
	  'There are no inputs. Examples:' \
	  '  make init' \
	  '  make validate' \
	  '  make plan' \
	  '  make apply' \
	  '' \
	  'First:' \
	  '  aws sso login --profile delivery' \
	  '  set TF_VAR_gitlab_token (plan and apply; .envrc does this)'

check-aws:
	@if ! aws sts get-caller-identity >/dev/null 2>&1; then
	  echo "No AWS session for profile $$AWS_PROFILE. Run: aws sso login --profile $$AWS_PROFILE" >&2
	  exit 1
	fi

check-env:
	@for v in TF_VAR_gitlab_token; do
	  [ -n "$$(printenv $$v)" ] || { echo "$$v is not set (see .envrc)" >&2; exit 1; }
	done

init: check-aws
	terraform -chdir="$(TERRAFORM_DIR)" init -input=false \
	  -backend-config="region=$(TERRAFORM_STATE_REGION)" \
	  -backend-config="bucket=$(TERRAFORM_STATE_BUCKET)" \
	  -backend-config="key=$(TERRAFORM_STATE_KEY)"

validate:
	terraform -chdir="$(TERRAFORM_DIR)" validate

plan: check-env init
	terraform -chdir="$(TERRAFORM_DIR)" plan -input=false

# Terraform plans again and applies only after you type "yes" at its prompt, so input
# stays on.
apply: check-env init
	terraform -chdir="$(TERRAFORM_DIR)" apply
