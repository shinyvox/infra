# Credentials come from the operator's login on the host. Never put them here.
provider "aws" {
  region = "eu-west-2"

  # Stops an apply in the wrong account, such as the management account.
  allowed_account_ids = [var.shared_services_account_id]

  default_tags {
    tags = {
      ManagedBy = "terraform"
      Source    = "shinyvox/infra/foundation/bootstrap"
    }
  }
}
