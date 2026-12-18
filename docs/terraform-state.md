---
group: How we work
summary: "Where Terraform state lives, how to create the state bucket, and how to recover a state."
---

# Terraform state

(aspirational) The bucket has not been created yet. Until an operator does the [first apply](#create-the-bucket), no folder can use its state.

Terraform state is in one S3 bucket, `shinyvox-terraform-state`, in the AWS Shared Services account, in London (`eu-west-2`). [`foundation/bootstrap/`](../foundation/bootstrap/) defines the bucket.

- **One state for each folder.** The key is the folder's path, for example `foundation/github/terraform.tfstate`.
- **Locking.** Terraform puts a lock file beside the state (`use_lockfile`), so two runs cannot change it at the same time.
- **Old versions.** The bucket keeps replaced and deleted versions for 90 days.
- **Access.** The bucket is private, encrypted, and accepts only HTTPS. State can contain secrets, so never copy it into a repo, an issue or a chat.

Only an operator on the host can read the state. The devcontainer has no AWS credentials, so `terraform plan` does not work there. `terraform validate` does: first run `terraform init -backend=false`.

## Use the bucket from a new folder

Add this to the folder's `terraform` block. Change `key` to the folder's path. Backend blocks cannot use variables, so the name is repeated.

```hcl
backend "s3" {
  bucket       = "shinyvox-terraform-state"
  key          = "envs/staging/terraform.tfstate"
  region       = "eu-west-2"
  encrypt      = true
  use_lockfile = true
}
```

## Create the bucket

An operator does this once, on the host, after the pull request is merged. Bootstrap keeps its own state in the bucket that it creates. Thus the first apply uses a temporary local state, which then moves to the bucket.

Before you start, sign in to the Shared Services account with short-lived credentials. Do not use access keys. To check the account, run `aws sts get-caller-identity`.

1. Go to the folder, and set the account ID. Git ignores this file.

   ```bash
   cd foundation/bootstrap
   echo 'shared_services_account_id = "{account ID}"' > terraform.tfvars
   ```

2. Use a local state for now. Git ignores this file too.

   ```bash
   printf 'terraform {\n  backend "local" {}\n}\n' > backend_override.tf
   ```

3. Create the bucket. Read the plan before you accept it.

   ```bash
   terraform init
   terraform apply
   ```

   Bucket names are unique across all AWS accounts. If the name is taken, change it in `state_bucket.tf` and in every `backend` block.

4. Move the state to the bucket. Answer `yes` when Terraform asks to copy it.

   ```bash
   rm backend_override.tf
   terraform init -migrate-state
   ```

5. Check the result. The plan must show no changes.

   ```bash
   terraform plan
   ```

6. Delete the local copies.

   ```bash
   rm terraform.tfstate*
   ```

Then open a pull request that removes the `(aspirational)` note from this page.

## Recover a state

Every apply keeps the previous state as an older version. To go back to one, an operator finds the version and copies it over the current state:

```bash
aws s3api list-object-versions --bucket shinyvox-terraform-state --prefix {key}
aws s3api copy-object --bucket shinyvox-terraform-state --key {key} \
  --copy-source 'shinyvox-terraform-state/{key}?versionId={version ID}'
```

Then run `terraform plan`, and check that it matches what exists.
