---
group: How we work
summary: "How this public repo uses private values, such as account IDs, without containing them."
---

# Private values

This repo is public, and everything in git stays public. Some Terraform needs values that we do not publish, such as account IDs and email addresses. The hub has the [rule for every repo](https://github.com/shinyvox/shinyvox/blob/main/docs/conventions.md#work-in-public). This page shows how it works for Terraform.

1. **The code declares the value.** `variables.tf` has the name, a description and a validation.
2. **A script gets the value.** [`scripts/make-tfvars.sh`](../scripts/make-tfvars.sh) reads it from AWS and writes `terraform.tfvars`.
3. **An example shows the shape.** Each folder has a `terraform.tfvars.example` with made-up values, so a reader can see what the script writes.
4. **Git ignores the real file.** You can delete the file and make it again at any time.

## Make the file

An operator does this on the host, after signing in to AWS:

```bash
scripts/make-tfvars.sh organization
```

Do it on a new machine, in a new worktree, and when a value changes in AWS.

The values come from AWS, so Terraform does not notice when someone changes one there and you make the file again.

## Where to put a value

| Value | Example | Where |
|---|---|---|
| Ordinary setting | Memory size | In the code |
| Private | Account ID, email address | A variable, set by the script |
| Secret | Password, API key | Never in `terraform.tfvars`, the code or the state |

## Add a private value

1. Add the variable to the folder's `variables.tf`.
2. Add the lookup to `scripts/make-tfvars.sh`.
3. Add a made-up value to the folder's `terraform.tfvars.example`.
