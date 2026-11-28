variable "delivery_account_id" {
  description = "Account ID of Reifnir-Delivery, whose GitLab pipeline roles (and, for the admin role, AWSAdministratorAccess Identity Center users) are the only principals trusted by ReifnirDeliveryAutomationAdmin and ReifnirDeliveryAutomationReadOnly."
  type        = string
  nullable    = false
}

variable "organization_root_id" {
  description = "ID of the organization root (r-...). The StackSet targets it, so every member account gets the roles."
  type        = string
  nullable    = false
}

variable "organization_id" {
  description = "ID of the organization (o-...). The Delivery pipeline roles can assume automation roles only in its accounts."
  type        = string
  nullable    = false
}
