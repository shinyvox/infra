# Adopts what was created by hand. Delete this file after the first apply: the
# lookups find things by name, so they would fail after a rename.

locals {
  account_ids = { for account in data.aws_organizations_organization.current.accounts : account.name => account.id }
}

data "aws_organizations_organization" "current" {}

data "aws_identitystore_group" "operators" {
  identity_store_id = local.identity_store_id

  alternate_identifier {
    unique_attribute {
      attribute_path  = "DisplayName"
      attribute_value = "operators"
    }
  }
}

data "aws_ssoadmin_permission_set" "administrator_access" {
  instance_arn = local.instance_arn
  name         = "AdministratorAccess"
}

import {
  to = aws_organizations_organization.main
  id = data.aws_organizations_organization.current.id
}

import {
  for_each = local.member_accounts
  to       = aws_organizations_account.member[each.key]
  id       = local.account_ids[each.value]
}

import {
  to = aws_iam_organizations_features.root_access
  id = data.aws_organizations_organization.current.id
}

import {
  to = aws_identitystore_group.operators
  id = "${local.identity_store_id}/${data.aws_identitystore_group.operators.group_id}"
}

import {
  to = aws_ssoadmin_permission_set.administrator_access
  id = "${data.aws_ssoadmin_permission_set.administrator_access.arn},${local.instance_arn}"
}

import {
  to = aws_ssoadmin_managed_policy_attachment.administrator_access
  id = join(",", [
    "arn:aws:iam::aws:policy/AdministratorAccess",
    data.aws_ssoadmin_permission_set.administrator_access.arn,
    local.instance_arn,
  ])
}

# The management assignment is new, so it has no import.
import {
  to = aws_ssoadmin_account_assignment.operators["shared_services"]
  id = join(",", [
    data.aws_identitystore_group.operators.group_id,
    "GROUP",
    local.account_ids["ShinyVox Shared Services"],
    "AWS_ACCOUNT",
    data.aws_ssoadmin_permission_set.administrator_access.arn,
    local.instance_arn,
  ])
}
