# Bootstrap

> **Applied by hand.** CI never applies this folder. A merge changes nothing until an operator runs `terraform apply`. See [how to change the foundation](../../docs/change-foundation.md).

The S3 bucket that holds the Terraform state of every folder. It must exist before anything else here can be applied.

Details: [terraform-state.md](../../docs/terraform-state.md).
