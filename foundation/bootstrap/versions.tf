terraform {
  required_version = "~> 1.17"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.75"
    }
  }

  # This bucket is defined in state_bucket.tf. The first apply needs a
  # temporary local backend: see docs/terraform-state.md.
  backend "s3" {
    bucket       = "shinyvox-terraform-state"
    key          = "foundation/bootstrap/terraform.tfstate"
    region       = "eu-west-2"
    encrypt      = true
    use_lockfile = true
  }
}

# Credentials come from the operator's login on the host. Never put them here.
provider "aws" {
  region = "eu-west-2"

  # Stops an apply in the wrong account, such as the management account.
  allowed_account_ids = [var.foundation_account_id]

  default_tags {
    tags = {
      ManagedBy = "terraform"
      Source    = "shinyvox/infra/foundation/bootstrap"
    }
  }
}
