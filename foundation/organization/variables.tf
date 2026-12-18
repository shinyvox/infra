# scripts/make-tfvars.sh sets these in terraform.tfvars, which git ignores.

variable "account_emails" {
  type        = map(string)
  description = "Email address of each member account."

  validation {
    condition     = toset(keys(var.account_emails)) == toset(["production", "shared_services", "staging"])
    error_message = "Give one email address for each of production, shared_services and staging."
  }
}

variable "management_account_id" {
  type        = string
  description = "ID of the AWS management account."

  validation {
    condition     = can(regex("^[0-9]{12}$", var.management_account_id))
    error_message = "An AWS account ID is 12 digits."
  }
}
