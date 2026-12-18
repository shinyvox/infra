---
group: How we work
summary: "Runbook for operators: sign in to AWS, set the local inputs, and plan and apply a change."
---

# Run Terraform

For an operator, on the host. The devcontainer has no AWS credentials.

This repo is public. Never commit account IDs, email addresses or `terraform.tfvars`.

## Set up a machine (once)

1. Install the AWS CLI (version 2) and Terraform. Use the Terraform version in the hub's [`devcontainer.json`](https://github.com/shinyvox/shinyvox/blob/main/.devcontainer/devcontainer.json). On macOS:

   ```bash
   brew install awscli tfenv
   tfenv install {version}
   tfenv use {version}
   ```

2. Add this to `~/.aws/config`. The access portal URL is on the dashboard of IAM Identity Center, in the AWS management account. The account ID is in the access portal.

   ```ini
   [sso-session shinyvox]
   sso_start_url = {access portal URL}
   sso_region = eu-west-2
   sso_registration_scopes = sso:account:access

   [profile shinyvox-shared-services]
   sso_session = shinyvox
   sso_account_id = {Shared Services account ID}
   sso_role_name = AdministratorAccess
   region = eu-west-2
   ```

Use this profile, not `aws login` with a profile that switches role. Terraform cannot use that combination ([known bug](https://github.com/aws/aws-sdk-go-v2/issues/3446)).

## Sign in

Do this in each new terminal:

```bash
export AWS_PROFILE=shinyvox-shared-services
aws sso login
aws sts get-caller-identity
```

The last command must show the Shared Services account. If a later command says that the session or token expired, run `aws sso login` again.

## Set the inputs of a folder

A folder with a `variables.tf` can need a `terraform.tfvars`. Git ignores this file, so make it again on a new machine or in a new worktree.

For `foundation/bootstrap/`, after you sign in:

```bash
cd foundation/bootstrap
echo "shared_services_account_id = \"$(aws sts get-caller-identity --profile shinyvox-shared-services --query Account --output text)\"" > terraform.tfvars
```

Terraform uses this ID to refuse to run in the wrong account. Always take it from the named profile, not from the current login.

If the file is missing, Terraform asks for the value.

## Plan and apply a change

1. Plan from the branch, and read the plan. Stop if it destroys or replaces something that you do not expect.

   ```bash
   cd foundation/{folder}
   terraform init
   terraform plan
   ```

2. Merge the pull request.
3. Apply from an up-to-date `main`. Read the plan again before you answer `yes`.

   ```bash
   git pull
   terraform init
   terraform apply
   ```

4. Run `terraform plan` again. It must show no changes.

`foundation/github/` also needs a GitHub login: see [github.md](github.md).

## If something goes wrong

- **An apply stops before the end:** do not delete anything. Correct the cause, then run `terraform apply` again.
- **The state is locked:** another run is using it. Wait for that run. If you are sure that no run is active, run `terraform force-unlock {lock ID}`. The error shows the ID.
- **The state is wrong or lost:** see [Recover a state](terraform-state.md#recover-a-state).
