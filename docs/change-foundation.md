---
group: How we work
summary: "The folders that an operator applies by hand, why, and how to make common changes to them."
---

# Change the foundation

**An operator applies every folder in `foundation/` by hand. Merging a pull request does not change anything.** After the merge, the operator must apply it.

This is on purpose. These folders decide who can get into each AWS account, what protects `main`, and (aspirational) what CI may do. A CI role that could apply them could give itself access to everything, including production. They also change rarely, so automation would save little time.

Each folder includes the [`applied_by_hand`](../modules/applied_by_hand/) module. It stops the plan unless a person with admin access runs it. It prevents mistakes, not attacks: the real protection is that CI roles get no permission here.

## What each folder needs

| Folder | What it changes | Sign in to | Make `terraform.tfvars` |
|---|---|---|---|
| `foundation/bootstrap/` | The state bucket | `shinyvox-shared-services` | `scripts/make-tfvars.sh bootstrap` |
| `foundation/github/` | Rules on GitHub repos | `shinyvox-shared-services`, and GitHub (`gh auth login`) | Not needed |
| `foundation/organization/` | AWS accounts, and who can sign in to them | `shinyvox-management` and `shinyvox-shared-services` | `scripts/make-tfvars.sh organization` |

To make `terraform.tfvars`, sign in to `shinyvox-management`, for both folders.

## Steps for every change

1. Change the code on a branch, and open a pull request.
2. Plan from the branch, and put the last line of the plan in the pull request. Do not paste the full plan: it can contain private values.
3. Merge the pull request.
4. Apply from `main` immediately. Until then, the code and the real settings do not match.
5. Plan again. It must show no changes.

For the commands, see [run-terraform.md](run-terraform.md).

## Common changes

### GitHub

- **Protect a new repo:** add its name to `protected_repos` in [`rulesets.tf`](../foundation/github/rulesets.tf).
- **Change the rules for `main`:** edit the ruleset in the same file. It applies to every repo in the list. After the apply, check the setting that Terraform cannot manage: see [github.md](github.md).

### AWS organization

- **Add or remove a person:** use the Identity Center console, not Terraform. Put the person in a group there.
- **Give `operators` access to another account:** add it to `operator_accounts` in [`identity_center.tf`](../foundation/organization/identity_center.tf).
- **Add an AWS account:**
  1. Create it in the AWS Organizations console.
  2. Add its name to `member_accounts` in [`accounts.tf`](../foundation/organization/accounts.tf).
  3. Add its email address to the validation in `variables.tf` and to `terraform.tfvars.example`.
  4. Add an `import` block for it. The plan must show 1 to import, and no account to add.

### Bootstrap

- **Change the state bucket:** edit [`state_bucket.tf`](../foundation/bootstrap/state_bucket.tf). Stop if the plan destroys or replaces the bucket: it holds every state.

## If you lose access to AWS

Sign in to the management account as the emergency admin IAM user. Terraform does not manage this user, so a bad change here cannot remove it. Correct the access in the Identity Center console, then correct the code.
