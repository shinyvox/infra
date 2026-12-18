# CLAUDE.md

@../shinyvox/CLAUDE.md

The hub's rules above apply here too. The hub is at `../shinyvox`, beside this repo in the org folder. Paths it mentions, such as `docs/conventions.md`, are inside it.

## This repo

Org-wide infrastructure as code for ShinyVox. Terraform for GitHub settings is in `foundation/github/`; see `docs/github.md`. Before you add Terraform, read `docs/repo-layout.md`. Check changes with `terraform fmt -check`, `terraform validate` and `terraform plan`. Never run `terraform apply`: an operator does that.
