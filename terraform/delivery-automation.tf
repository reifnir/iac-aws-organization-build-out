module "delivery_automation" {
  source = "./modules/delivery-automation"

  delivery_account_id = one([
    for account in data.aws_organizations_organization.this.accounts : account.id
    if account.name == "Reifnir-Delivery"
  ])
  organization_id      = data.aws_organizations_organization.this.id
  organization_root_id = data.aws_organizations_organization.this.roots[0].id
}

# The module was renamed from delivery_execution_role. The stack and StackSet names
# change with it, so they are still replaced; this only keeps the plan showing a
# replacement rather than an unrelated destroy and create. Remove after apply.
moved {
  from = module.delivery_execution_role
  to   = module.delivery_automation
}
