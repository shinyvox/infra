terraform {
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
