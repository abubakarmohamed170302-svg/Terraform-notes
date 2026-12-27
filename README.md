# Terraform Notes

This repository documents my Terraform learning and practical Infrastructure as Code exercises from the CoderCo DevOps Academy.

---

## New to Terraform?

Start with the [beginner learning guide](./START-HERE.md): plain-English explanations, worked examples, a guided walkthrough of the existing projects, troubleshooting, chapter order and self-check questions. Then use the detailed chapters below at your own pace.

## Repository Contents

1. [Terraform and Infrastructure as Code](./01-terraform-and-iac.md)
2. [Installation, Providers and Core Workflow](./02-installation-providers-workflow.md)
3. [Resources and an AWS EC2 Example](./03-resources-and-ec2.md)
4. [Terraform State and Remote Backends](./04-state-and-backends.md)
5. [Importing Existing Infrastructure](./05-importing-infrastructure.md)
6. [Variables, Locals and Outputs](./06-variables-locals-outputs.md)
7. [Terraform Modules](./07-modules.md)
8. [Best Practices and Interview Questions](./08-best-practices-interview.md)
9. [Advanced Terraform: Expressions and Meta-Arguments](./09-advanced-terraform.md)

---

## Final Assignments

Both assignments were deployed, verified and destroyed in AWS London on 19 December 2026. The automated validation and live verification summaries are linked below; screenshots are retained privately pending approval to publish cropped copies.

1. [Deploy WordPress on AWS](./assignments/01-wordpress-aws/README.md)
2. [Deploy NGINX with Cloud-Init](./assignments/02-ec2-cloud-init/README.md)

[View the final assignments overview](./assignments/README.md)

---

## Core Workflow

```text
Write configuration -> terraform fmt -> terraform init -> terraform validate
        -> terraform plan -> review -> terraform apply -> verify
```

---

## Essential Commands

| Command | Purpose |
|---|---|
| `terraform version` | Display the installed version |
| `terraform fmt -recursive` | Format Terraform files |
| `terraform init` | Initialise providers, modules and backend |
| `terraform validate` | Check syntax and internal consistency |
| `terraform plan` | Preview proposed changes |
| `terraform apply` | Create or update infrastructure |
| `terraform destroy` | Destroy resources managed by the configuration |
| `terraform output` | Display output values |
| `terraform state list` | List resources recorded in state |
| `terraform import` | Associate an existing object with a resource address |

---

## Practice Projects

- [AWS EC2 example](./examples/ec2) — a reusable configuration that uses input variables, locals, validation and outputs.
- [Advanced expressions lab](./examples/advanced-expressions/README.md) — practise loops, functions and templates using local Terraform resources without provisioning AWS infrastructure. Runtime verification pending.

> Never commit AWS credentials, private keys, state files, plan files or sensitive variable values.

---

## Author

**Abubakar Mohamed** — Aspiring DevOps Engineer completing the CoderCo DevOps Academy.

[Connect with me on LinkedIn](https://www.linkedin.com/in/abubakar-mohamed-3047a5211/)
