---
group: How we work
summary: "The GitHub settings defined in Terraform, and how to check and apply them."
---

# GitHub settings

Terraform in [`foundation/github/`](../foundation/github/) defines the GitHub settings of ShinyVox repos. So far it covers one thing: the ruleset on `main`.

An operator applies it by hand: see [change-foundation.md](change-foundation.md). Its state is in the [S3 state bucket](terraform-state.md).

(aspirational) Repos, teams and team membership are not defined yet.

## The `Protect main` ruleset

[`rulesets.tf`](../foundation/github/rulesets.tf) lists the repos it applies to. In each repo:

- `main` changes only through a pull request, merged by squash or rebase.
- `main` has a linear history. Nobody can force-push to it or delete it.
- Nobody can bypass these rules, including admins.
- No approval is required. GitHub does not let authors approve their own pull requests, so a required approval would block a sole operator.

The rulesets were created by hand, and imported on 2026-12-18. The `import` blocks stay: they can rebuild lost state.

The live rulesets also have `require_extra_approval_for_unattributed_changes` turned on. Version 6.13.0 of the GitHub provider does not support this setting, so Terraform cannot show or manage it. After an apply that changes a ruleset, check the setting on GitHub.

## Check a change

In the devcontainer, or anywhere without AWS credentials:

```bash
cd foundation/github
terraform init -backend=false
terraform fmt -check
terraform validate
```

An operator plans the change on the host. The plan reads the state from S3, so it needs a login to the AWS Shared Services account and a GitHub login:

```bash
terraform init
terraform plan
```

If nothing has changed, the plan shows no changes.

## Apply a change

An operator applies the change after its pull request is merged. The apply needs a login to the AWS Shared Services account, and a GitHub login with permission to administer the repos. For the steps, see [run-terraform.md](run-terraform.md).
