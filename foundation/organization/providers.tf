# The profiles are in the operator's ~/.aws/config, on the host. See
# docs/organization.md. Never put credentials here.
provider "aws" {
  profile = "shinyvox-management"
  region  = "eu-west-2"
}
