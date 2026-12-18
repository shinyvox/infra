# Runs without AWS: terraform init && terraform test
mock_provider "aws" {}

run "allows_operator" {
  command = plan

  override_data {
    target = data.aws_caller_identity.current
    values = { arn = "arn:aws:sts::111111111111:assumed-role/AWSReservedSSO_AdministratorAccess_ab12/operator" }
  }
}

run "allows_emergency_admin" {
  command = plan

  override_data {
    target = data.aws_caller_identity.current
    values = { arn = "arn:aws:iam::111111111111:user/admin" }
  }
}

run "stops_read_only_person" {
  command = plan

  override_data {
    target = data.aws_caller_identity.current
    values = { arn = "arn:aws:sts::111111111111:assumed-role/AWSReservedSSO_ReadOnlyAccess_cd34/developer" }
  }

  expect_failures = [data.aws_caller_identity.current]
}

run "stops_ci_role" {
  command = plan

  override_data {
    target = data.aws_caller_identity.current
    values = { arn = "arn:aws:sts::111111111111:assumed-role/codebuild-apply-staging/AWSCodeBuild" }
  }

  expect_failures = [data.aws_caller_identity.current]
}

run "stops_root_user" {
  command = plan

  override_data {
    target = data.aws_caller_identity.current
    values = { arn = "arn:aws:iam::111111111111:root" }
  }

  expect_failures = [data.aws_caller_identity.current]
}
