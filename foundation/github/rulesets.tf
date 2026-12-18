locals {
  # Repos whose default branch only changes through a pull request.
  protected_repos = toset([
    "infra",
    "shinyvox",
  ])

  # Rulesets that were created by hand, and their GitHub IDs. A repo whose
  # ruleset Terraform creates does not need an entry.
  existing_rulesets = {
    infra    = 29500182
    shinyvox = 29499743
  }
}

# Adopt the existing rulesets instead of creating duplicates. These blocks do
# nothing once the rulesets are in state. Keep them: they can rebuild lost state.
import {
  for_each = local.existing_rulesets
  to       = github_repository_ruleset.main[each.key]
  id       = "${each.key}:${each.value}"
}

resource "github_repository_ruleset" "main" {
  for_each = local.protected_repos

  name        = "Protect main"
  repository  = each.key
  target      = "branch"
  enforcement = "active"

  # No bypass_actors: the rules apply to admins too.

  conditions {
    ref_name {
      include = ["~DEFAULT_BRANCH"]
      exclude = []
    }
  }

  rules {
    deletion                = true
    non_fast_forward        = true
    required_linear_history = true

    pull_request {
      allowed_merge_methods = ["squash", "rebase"]

      # GitHub does not let authors approve their own pull requests, so
      # requiring an approval would block a sole operator.
      required_approving_review_count = 0
      require_code_owner_review       = false
    }
  }
}
