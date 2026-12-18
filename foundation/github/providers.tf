# Only the applied_by_hand check uses AWS. It uses the same login as the state.
provider "aws" {
  region = "eu-west-2"
}

# Credentials come from the environment or the gh login. Never put them here.
provider "github" {
  owner = "shinyvox"
}
