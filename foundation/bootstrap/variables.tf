variable "foundation_account_id" {
  description = "ID of the AWS foundation account. Set it in terraform.tfvars, which git ignores."
  type        = string

  validation {
    condition     = can(regex("^[0-9]{12}$", var.foundation_account_id))
    error_message = "An AWS account ID is 12 digits."
  }
}
