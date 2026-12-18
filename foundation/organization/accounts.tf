locals {
  # The member accounts. The management account is not in this list: it owns the
  # organization.
  member_accounts = toset([
    "ShinyVox Production",
    "ShinyVox Shared Services",
    "ShinyVox Staging",
  ])

  # This repo is public, so account IDs and email addresses are looked up.
  accounts = { for account in data.aws_organizations_organization.current.accounts : account.name => account }
}

data "aws_caller_identity" "current" {}

data "aws_organizations_organization" "current" {
  lifecycle {
    postcondition {
      condition     = self.master_account_id == data.aws_caller_identity.current.account_id
      error_message = "Sign in to the management account: the shinyvox-management profile uses a different one."
    }
  }
}

resource "aws_organizations_organization" "main" {
  feature_set = "ALL"

  aws_service_access_principals = [
    "iam.amazonaws.com", # root access management
    "sso.amazonaws.com", # IAM Identity Center
  ]

  lifecycle {
    prevent_destroy = true
  }
}

# The accounts were created by hand. role_name and iam_user_access_to_billing
# are left out because AWS does not return them: setting them on an imported
# account makes Terraform plan to replace it.
resource "aws_organizations_account" "member" {
  for_each = local.member_accounts

  name  = each.key
  email = local.accounts[each.key].email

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
