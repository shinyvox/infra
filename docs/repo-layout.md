---
group: Start here
summary: "How the Terraform in this repo is organised: foundation, modules and environments."
---

# Repo layout

(aspirational) Only the folders in `foundation/` exist. Bootstrap defines only the state bucket so far, and organization does not define budgets. The rest shows where things will go.

```
foundation/        # exists once, shared by everything
  bootstrap/       # Terraform state bucket, CodeBuild, CI roles
  github/          # GitHub settings: rulesets, later teams
  organization/    # AWS accounts, sign-in for people, budgets
modules/           # reusable definitions, never applied on their own
envs/              # one folder for each environment
  staging/
  production/
```

## The three parts

| Part | What it holds | State |
|---|---|---|
| `foundation/` | Things that exist once. The environments depend on them. The foundation is not an environment. | One for each folder |
| `modules/` | Reusable definitions of what an environment contains. | None |
| `envs/` | The real environments. Each one calls the modules with its own values. | One for each folder |

Separate state limits mistakes. A change to staging cannot change production or GitHub. Every state is in one S3 bucket: see [terraform-state.md](terraform-state.md).

## Where to put a change

- **It exists once, and all environments share it:** put it in a folder in `foundation/`.
- **Each environment needs its own copy:** put it in a module. Call the module from each folder in `envs/`.
- **Only the value is different between environments:** make it an input of the module. Set it in `envs/`.

## Rules

- A module does not contain account IDs, or logic for a specific environment such as `if production`.
- Keep the folders in `envs/` thin. If you define a resource there, it probably belongs in a module.
- Put IAM roles for people and CI in `foundation/`. Put a role that a workload runs as in the same module as the workload.
- Create a folder only when there is something to put in it.
- Give each folder that Terraform runs in a short `README.md`: what it defines, who applies it, and a link to the detail in `docs/`.
- Name files by the [HashiCorp style guide](https://developer.hashicorp.com/terraform/language/style#file-names): `terraform.tf` for versions, `backend.tf` for the backend, `providers.tf` for providers and `variables.tf` for inputs.
- In `foundation/`, put resources in files named after what they define, such as `rulesets.tf`. Keep an empty `main.tf`, because the standard module structure expects one. In `envs/`, put the module calls in `main.tf`.

## Who applies changes

- **`foundation/`:** an operator applies it by hand, always. CI does not manage its own permissions. See [change-foundation.md](change-foundation.md).
- **`envs/`:** (aspirational) CodeBuild applies it after the pull request is merged.
