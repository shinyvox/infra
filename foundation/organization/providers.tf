# The profiles are in the operator's ~/.aws/config, on the host. See
# docs/organization.md. Never put credentials here.
provider "aws" {
  profile = "shinyvox-management"
  region  = "eu-west-2"

  # Stops an apply in the wrong account.
  allowed_account_ids = [var.management_account_id]
}
