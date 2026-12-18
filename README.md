# ShinyVox infra

Org-wide infrastructure as code for [ShinyVox](https://github.com/shinyvox/shinyvox#readme).

So far this repo defines the ruleset that protects `main`, in [`foundation/github/`](foundation/github/), and the S3 bucket for Terraform state, in [`foundation/bootstrap/`](foundation/bootstrap/). [`foundation/organization/`](foundation/organization/) defines the AWS accounts and who can sign in to them. (aspirational) The ruleset config has not been applied, and nothing else below is built yet.

## What this repo owns

- GitHub teams and their membership.
- The agent registry and runbooks.
- How review policy is enforced on GitHub.
- Infra CI.
- Terraform state.
- The AWS organization, its accounts, and access for people.

## What it doesn't own

Cross-cutting principles, terms, decisions and the issue tracker. Those are in the [hub](https://github.com/shinyvox/shinyvox#readme).

## Where to start

- To set up a machine and work on a branch, follow the hub's [getting started](https://github.com/shinyvox/shinyvox/blob/main/docs/getting-started.md).
- To see how the Terraform is organised, read [docs/repo-layout.md](docs/repo-layout.md).
- For this repo's docs, see [docs/index.md](docs/index.md).
