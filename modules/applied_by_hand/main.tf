# Stops a plan unless an operator runs it: a person with admin access. It
# creates nothing. This prevents mistakes. What keeps CI out is that its roles
# have no permission to change the foundation.
#
# tflint-ignore: terraform_unused_declarations # only its postcondition is used
data "aws_caller_identity" "current" {
  lifecycle {
    postcondition {
      condition = anytrue([
        # An operator, through IAM Identity Center. AWS reserves this prefix.
        strcontains(self.arn, ":assumed-role/AWSReservedSSO_AdministratorAccess_"),
        # The emergency admin IAM user.
        strcontains(self.arn, ":user/"),
      ])
      error_message = "This folder is applied by hand, by an operator. Sign in with admin access: see docs/change-foundation.md."
    }
  }
}
