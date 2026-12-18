locals {
  # The management account is not in this list: it owns the organization.
  member_accounts = {
    production      = "ShinyVox Production"
    shared_services = "ShinyVox Shared Services"
    staging         = "ShinyVox Staging"
  }
}

resource "aws_organizations_organization" "main" {
  feature_set = "ALL"

  aws_service_access_principals = [
    "iam.amazonaws.com", # root access management
    "sso.amazonaws.com", # IAM Identity Center
  ]

  # Allows guardrails on accounts. None are defined yet.
  enabled_policy_types = ["SERVICE_CONTROL_POLICY"]

  lifecycle {
    prevent_destroy = true
  }
}

# The accounts were created by hand. role_name and iam_user_access_to_billing
# are left out because AWS does not return them: setting them on an imported
# account makes Terraform plan to replace it.
resource "aws_organizations_account" "member" {
  for_each = local.member_accounts

  name  = each.value
  email = var.account_emails[each.key]

  lifecycle {
    prevent_destroy = true
  }
}

# Member accounts have no root login. Root-only tasks are done from the
# management account.
resource "aws_iam_organizations_features" "root_access" {
  enabled_features = [
    "RootCredentialsManagement",
    "RootSessions",
  ]

  depends_on = [aws_organizations_organization.main]
}
