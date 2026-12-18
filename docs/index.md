# ShinyVox infra docs

Cross-cutting docs are in the [hub](https://github.com/shinyvox/shinyvox/blob/main/docs/index.md).

| Document | Summary |
|---|---|
| [repo-layout.md](repo-layout.md) | How the Terraform in this repo is organised: foundation, modules and environments. |
| [terraform-state.md](terraform-state.md) | Where Terraform state lives, how to create the state bucket, and how to recover a state. |
| [run-terraform.md](run-terraform.md) | Runbook for operators: sign in to AWS, set the local inputs, and plan and apply a change. |
| [github.md](github.md) | The GitHub settings defined in Terraform, and how to check and apply them. |
| [change-foundation.md](change-foundation.md) | The folders that an operator applies by hand, why, and how to make common changes to them. |
| [private-values.md](private-values.md) | How this public repo uses private values, such as account IDs, without containing them. |
| [organization.md](organization.md) | The AWS accounts and who can sign in to them, as defined in Terraform, and how to change them. |
