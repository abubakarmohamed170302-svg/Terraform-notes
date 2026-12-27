# Start here: Terraform from zero

You do not need to have used Terraform before. It helps to know what Linux, AWS, EC2 and Git are, but the first example below does not require an AWS account.

## 1. The problem Terraform solves

Imagine you create a web server in the AWS Console: select a region, create a security group, launch an instance and install a web server. Tomorrow you need the same setup again. Clicking through the console is slow, and it is easy to forget a setting.

**Infrastructure as Code (IaC)** means describing infrastructure in files instead of repeatedly creating it by hand. Terraform reads those files, compares the requested infrastructure with what it manages, and produces a plan.

```text
You write the desired infrastructure
                ↓
Terraform compares configuration, state and real resources
                ↓
You review the plan
                ↓
Terraform calls provider APIs to make approved changes
```

Terraform doesn't replace AWS. AWS supplies the actual infrastructure; Terraform is the tool you use to request and manage it. An EC2 instance is a virtual server. A security group is a virtual firewall controlling its traffic. An AMI is the machine image it boots from.

## 2. Understand the building blocks

| Term | Plain English | In a real project |
|---|---|---|
| Provider | Plugin for a platform | AWS provider talks to the AWS API |
| Resource | Something Terraform manages | EC2 instance or security group |
| Data source | Reads an existing object | Look up a suitable Ubuntu AMI |
| Variable | An input you can change | Region or instance size |
| Local | A named calculation or repeated value | Standard project tags |
| Output | Information returned to you | Website URL |
| State | Terraform's record linking configuration to managed objects | Tracks actual resource IDs |
| Module | Reusable collection of Terraform files | A standard network setup |
| Backend | Where and how state is stored | Local file or a configured remote store |

The language is HCL (HashiCorp Configuration Language). Terraform reads all the .tf files in one working directory together. File names such as main.tf, variables.tf, outputs.tf and providers.tf are conventions that make the project easier to understand, not separate execution phases.

## 3. Your first working example — no AWS costs

Create a **new empty scratch directory**, outside the repository's real AWS assignments. Check that you have Terraform installed using `terraform version`. This exercise requires Terraform 1.4 or newer.

Create a file named `main.tf`:

```hcl
variable "student_name" {
  type    = string
  default = "DevOps learner"
}

resource "terraform_data" "welcome" {
  input = "Hello, ${var.student_name}"
}

output "message" {
  value = terraform_data.welcome.output
}
```

What's happening?

- `variable` declares an input named student_name; default is used if you provide nothing.
- `resource "terraform_data" "welcome"` declares a built-in resource type and gives this instance a local name. It records a value in state, not an actual cloud server.
- The input uses interpolation to insert the variable into a string.
- `output` exposes the resulting message.

Enter the scratch directory in your terminal and run each command in order.

| Command | Why you run it |
|---|---|
| `terraform fmt` | Format the HCL consistently |
| `terraform init` | Prepare this working directory and initialise its backend/modules/providers |
| `terraform validate` | Check configuration structure and references |
| `terraform plan` | Preview what Terraform intends to change |
| `terraform apply` | Review the plan and approve the change |
| `terraform output message` | Display the resulting output |
| `terraform state list` | List objects currently tracked in this state |
| `terraform plan` | Check how Terraform responds when nothing changed |

Expected after applying: Terraform displays the greeting and tracks `terraform_data.welcome`. A second unchanged plan should show no resource changes. These are expected learning outcomes, not a claim that you personally ran this new exercise.

Try changing the default name and run plan again. Notice the difference between changing the code and actually applying it.

When finished, run `terraform destroy` **only from your dedicated scratch lab directory** and approve after reviewing the plan. This removes the managed training object from state; it does not delete the .tf source file.

## 4. Read a plan before applying it

| Symbol | Meaning |
|---|---|
| + | Create |
| ~ | Change in place |
| - | Destroy |
| -/+ | Destroy and recreate |
| +/- | Create replacement and then destroy old object |

A plan is a preview, not a guarantee of success. An AWS quota, permission or provider error can still stop an apply. Terraform may have created some resources before failing. Inspect the state and make a fresh plan instead of blindly replaying a saved plan.

For real projects use `terraform plan -out=tfplan`, read the proposed changes, then apply that saved plan only if it is still valid. Do not use auto-approve while learning. Never run destroy against an unfamiliar state or workspace.

## 5. How the actual portfolio projects work

Read the [NGINX assignment](assignments/02-ec2-cloud-init/README.md) first.

```text
HCL inputs → AWS provider → EC2 + security group
                                  ↓
                               cloud-init
                                  ↓
                         NGINX installed during boot
                                  ↓
                         browser loads custom page
```

Terraform provisions the EC2 instance and firewall. Cloud-init configures the operating system on first boot. NGINX is the web server that responds to HTTP. The output provides the location to test. Terraform does not itself install NGINX through HCL; it passes boot configuration to the instance.

Then explore the [WordPress project](assignments/01-wordpress-aws/README.md). WordPress needs a web server, PHP, a database and database credentials, so this assignment introduces more moving parts. It is an educational single-instance setup, not a high-availability production design.

Both real AWS assignments were deployed, checked and destroyed on 19 December 2026. The account's one-vCPU allowance required changing the instance type. The NGINX assignment also required troubleshooting IAM permissions before deployment succeeded. Read those documented outcomes to understand the difference between a syntax check, an API permission failure and a successful running application. Do not recreate AWS resources just to read the notes.

## 6. Learn each chapter in this order

| Read | What you should be able to explain afterwards |
|---|---|
| [01 — IaC](01-terraform-and-iac.md) | Why configuration is more repeatable than console clicking; desired state |
| [02 — Setup and workflow](02-installation-providers-workflow.md) | Provider installation, init, plan and apply |
| [03 — Resources](03-resources-and-ec2.md) | Read an EC2 block and understand references and dependencies |
| [04 — State](04-state-and-backends.md) | Why state is necessary, remote state and locking; why state is sensitive |
| [05 — Import](05-importing-infrastructure.md) | Bring an existing object under management; reconcile its config afterwards |
| [06 — Variables](06-variables-locals-outputs.md) | Replace hard-coded values with inputs; distinguish variables, locals and outputs |
| [07 — Modules](07-modules.md) | Reuse configuration with a clear input/output interface |
| [08 — Best practices](08-best-practices-interview.md) | Review changes, protect state and credentials, use least privilege |
| [09 — Advanced](09-advanced-terraform.md) | Use expressions, conditionals and loops once the basics make sense |

Try the [advanced local expressions lab](examples/advanced-expressions/README.md) when comfortable; its runtime verification is still marked pending. It is separate from the two verified AWS assignments.

## 7. Troubleshooting without guessing

| Symptom | First thing to check |
|---|---|
| Permission denied | Which AWS identity is active? Does it have the required specific action? |
| Quota exceeded | Which regional quota and instance type are involved? |
| Saved plan stale | State changed; read a fresh plan |
| Website unreachable | IP, security group, subnet route and cloud-init/service status |
| Unexpected replacement | Read why plan marks replacement; don't approve blindly |
| State lock | Check whether another legitimate operation is running; don't forcibly unlock without verifying |

**Security/cost habits:** protect state, tfvars with sensitive values and saved plans; never commit passwords or cloud keys. A sensitive output hides display, not necessarily the underlying value from state. Keep state access restricted. Use AWS labs only with explicit permission and a budget, and verify cleanup afterwards.

## 8. Quick recall — answer before looking

1. What is the difference between a provider and a resource?
2. Why is a plan useful even when configuration validates?
3. What does state do?
4. Is a variable the same as an output?
5. What configures NGINX in the real EC2 assignment?

<details>
<summary>Answers</summary>

1. A provider communicates with a platform; a resource describes an object it manages.
2. Validation checks configuration; plan shows intended actions including potentially destructive changes. API calls may still fail later.
3. State links declared addresses to managed objects and tracks information needed for reconciliation.
4. A variable feeds values into Terraform, an output exposes a result.
5. Cloud-init runs the boot-time configuration; Terraform provisions the infrastructure and supplies user data.

</details>

**Next step:** read one chapter, explain it in your own words, and run a small exercise. Move on when you can predict what the commands will do and troubleshoot the result—not just copy them.
