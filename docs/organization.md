---
group: How we work
summary: "The AWS accounts and who can sign in to them, as defined in Terraform, and how to change them."
---

# AWS organization

Terraform in [`foundation/organization/`](../foundation/organization/) defines the AWS organization, its accounts, and which people can get into which account.

(aspirational) The config has not been applied yet. Budgets, read-only access and guardrails on accounts are not defined yet.

## Accounts

| Account | What it holds |
|---|---|
| ShinyVox Management | Billing, the organization and IAM Identity Center. No workloads. |
| ShinyVox Shared Services | Things every environment uses, such as Terraform state. |
| ShinyVox Staging | The staging environment. |
| ShinyVox Production | The production environment. |

## Access for people

People sign in through IAM Identity Center. Access has three parts: a group, an account and a permission set.

| Group | Accounts | Permission set |
|---|---|---|
| `operators` | Management, Shared Services | `AdministratorAccess`, for 1 hour |

An administrator of the management account can give themselves access to every other account. Put a person in `operators` only if you trust them with everything.

To give `operators` access to another account, add it to `operator_accounts` in [`identity_center.tf`](../foundation/organization/identity_center.tf).

## What is not in Terraform

- **Users and group members.** This repo is public. Add them in the Identity Center console.
- **Account IDs and email addresses.** A script puts them in a file that git ignores: see [private-values.md](private-values.md).
- **Turning on Identity Center.** AWS only allows this by hand.

## Plan and apply

An operator does this on the host. This folder needs two profiles in `~/.aws/config`: `shinyvox-management` for the changes, and `shinyvox-shared-services` for the state. It ignores `AWS_PROFILE`.

1. Sign in to both profiles.
2. Run `scripts/make-tfvars.sh organization` from the root of the repo.
3. In `foundation/organization/`, run `terraform init` and `terraform plan`.

The first plan must show **9 to import, 1 to add, 0 to change, 0 to destroy**. The addition gives `operators` access to the management account. If the plan shows anything else, do not apply it.

After the first apply, delete `imports.tf` in a new pull request.
