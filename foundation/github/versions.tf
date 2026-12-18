terraform {
  required_version = "~> 1.17"

  required_providers {
    github = {
      source  = "integrations/github"
      version = "~> 6.13"
    }
  }

  # The bucket is defined in foundation/bootstrap/.
  backend "s3" {
    bucket       = "shinyvox-terraform-state"
    key          = "foundation/github/terraform.tfstate"
    region       = "eu-west-2"
    encrypt      = true
    use_lockfile = true
  }
}

# Credentials come from the environment or the gh login. Never put them here.
provider "github" {
  owner = "shinyvox"
}
