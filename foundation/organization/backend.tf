terraform {
  # The bucket is in the Shared Services account, and is defined in
  # foundation/bootstrap/. The provider works in the management account, so this
  # folder names a profile for each one instead of using AWS_PROFILE.
  backend "s3" {
    profile      = "shinyvox-shared-services"
    bucket       = "shinyvox-terraform-state"
    key          = "foundation/organization/terraform.tfstate"
    region       = "eu-west-2"
    encrypt      = true
    use_lockfile = true
  }
}
