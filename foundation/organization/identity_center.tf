locals {
  instance_arn      = one(data.aws_ssoadmin_instances.current.arns)
  identity_store_id = one(data.aws_ssoadmin_instances.current.identity_store_ids)

  # The accounts that operators can administer.
  operator_accounts = {
    management      = var.management_account_id
    shared_services = aws_organizations_account.member["shared_services"].id
  }
}

# Identity Center can only be turned on by hand, so Terraform looks it up.
data "aws_ssoadmin_instances" "current" {}

# Users and group members are not in Terraform, because this repo is public.
# Add them in the console.
resource "aws_identitystore_group" "operators" {
  identity_store_id = local.identity_store_id
  display_name      = "operators"
  description       = "People who run the infrastructure"
}

resource "aws_ssoadmin_permission_set" "administrator_access" {
  instance_arn     = local.instance_arn
  name             = "AdministratorAccess"
  session_duration = "PT1H"
}

resource "aws_ssoadmin_managed_policy_attachment" "administrator_access" {
  instance_arn       = local.instance_arn
  permission_set_arn = aws_ssoadmin_permission_set.administrator_access.arn
  managed_policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

resource "aws_ssoadmin_account_assignment" "operators" {
  for_each = local.operator_accounts

  instance_arn       = local.instance_arn
  permission_set_arn = aws_ssoadmin_permission_set.administrator_access.arn
  principal_id       = aws_identitystore_group.operators.group_id
  principal_type     = "GROUP"
  target_id          = each.value
  target_type        = "AWS_ACCOUNT"
}
