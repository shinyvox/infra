variable "shared_services_account_id" {
  description = "ID of the AWS Shared Services account. scripts/make-tfvars.sh sets it in terraform.tfvars, which git ignores."
  type        = string

  validation {
    condition     = can(regex("^[0-9]{12}$", var.shared_services_account_id))
    error_message = "An AWS account ID is 12 digits."
  }
}
