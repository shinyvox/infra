terraform {
  required_version = "~> 1.17"

  required_providers {
    github = {
      source  = "integrations/github"
      version = "~> 6.13"
    }
  }
}

# Credentials come from the environment or the gh login. Never put them here.
provider "github" {
  owner = "shinyvox"
}
