# CLAUDE.md

@../shinyvox/CLAUDE.md

The hub's rules above apply here too. The hub is at `../shinyvox`, beside this repo in the org folder. Paths it mentions, such as `docs/conventions.md`, are inside it.

## This repo

Org-wide infrastructure as code for ShinyVox. Terraform for GitHub settings is in `foundation/github/`; see `docs/github.md`. The S3 state bucket is in `foundation/bootstrap/`; see `docs/terraform-state.md`. Before you add Terraform, read `docs/repo-layout.md`. For account IDs, email addresses and other private values, follow `docs/private-values.md`. Check changes with `terraform fmt -check`, `terraform init -backend=false` and `terraform validate`. `terraform plan` needs AWS credentials, which the devcontainer does not have: an operator runs it on the host, by `docs/run-terraform.md`. Never run `terraform apply`: an operator does that. CI never applies `foundation/`, so after a change there, tell the operator to apply it: see `docs/change-foundation.md`.
