terraform {
  # The bucket is defined in foundation/bootstrap/.
  backend "s3" {
    bucket       = "shinyvox-terraform-state"
    key          = "foundation/github/terraform.tfstate"
    region       = "eu-west-2"
    encrypt      = true
    use_lockfile = true
  }
}
