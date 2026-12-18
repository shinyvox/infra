---
group: How we work
summary: "How this public repo uses private values, such as account IDs, without containing them."
---

# Private values

This repo is public, and everything in git stays public. Some Terraform needs values that we do not publish, such as account IDs and email addresses. The hub has the [rule for every repo](https://github.com/shinyvox/shinyvox/blob/main/docs/conventions.md#work-in-public). This page shows how it works for Terraform.

1. **The code declares the value.** `variables.tf` has the name, a description and a validation.
2. **A template shows the shape.** `terraform.tfvars.example` has a marker for each private value, for example `<shinyvox-staging:email>`.
3. **A script fills in the template.** [`scripts/make-tfvars.sh`](../scripts/make-tfvars.sh) gets each value from AWS and writes `terraform.tfvars`.
4. **Git ignores the real file.** You can delete the file and make it again at any time.

## Make the file

An operator does this on the host, after signing in to the `shinyvox-management` profile:

```bash
scripts/make-tfvars.sh organization
```

Do it on a new machine, in a new worktree, and when a value changes in AWS. The script only works for folders in `foundation/`.

The script accepts whatever AWS has. If someone changes an account's email address in AWS, the next file contains the new address, and Terraform gives no warning.

## Where to put a value

| Value | Example | Where |
|---|---|---|
| Ordinary setting | Memory size | In the code |
| Private | Account ID, email address | A variable, set by the script |
| Secret | Password, API key | Never in `terraform.tfvars`, the code or the state |

## Add a private value

1. Add the variable to the folder's `variables.tf`.
2. Add it to the folder's `terraform.tfvars.example`, with a marker. For a value that is not an account ID or email address, first add a new marker to the script.
