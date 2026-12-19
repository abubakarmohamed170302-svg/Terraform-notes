# Advanced Terraform: Expressions and Meta-Arguments

This chapter builds on variables, state and modules. The goal is to avoid repeating infrastructure definitions while keeping the configuration easy to read and review.

---

## 1. Local Development with LocalStack

LocalStack emulates selected AWS services locally. It is useful for experimenting with AWS-shaped APIs before using a real account. It does not reproduce every AWS service, feature, permission check or networking behaviour. Check the current LocalStack documentation for service and licence requirements before installing it.

A safer first step for learning Terraform syntax is the provider-free example in [examples/advanced-expressions](./examples/advanced-expressions/README.md). It uses the built-in `terraform_data` resource and does not create AWS resources.

## 2. The `count` Meta-Argument

`count` creates a numbered collection of similar resource instances. Imagine deploying three identical EC2 instances: you can define the resource once rather than copy it three times.

```hcl
resource "terraform_data" "worker" {
  count = 3
  input = "worker-${count.index + 1}"
}
```

The resource addresses are `terraform_data.worker[0]`, `[1]` and `[2]`. The index starts at zero. When an element is removed from the middle of a list used with `count`, later indices can shift. Check the plan before applying.

## 3. The `for_each` Meta-Argument

Use `for_each` when each instance has a meaningful, stable identity.

```hcl
resource "terraform_data" "environment" {
  for_each = toset(["dev", "staging", "prod"])
  input    = each.value
}
```

The address `terraform_data.environment["prod"]` stays meaningful if another environment is added or removed. With a map, `each.key` is the key and `each.value` is its associated value. For a set of strings, they are the same. Keys must be available when Terraform plans the operation; do not use random IDs or sensitive values as keys.

| Feature | count | for_each |
|---|---|---|
| Identity | Numeric index | Named key |
| Best for | Interchangeable instances | Individually configured instances |
| Reference | `[0]` | `["dev"]` |

Do not use both on one resource. When migrating existing resources between the two, plan state address changes deliberately (for example with `moved` blocks) to avoid unnecessary replacement.

## 4. Expressions and Conditionals

```hcl
variable "environment" {
  type    = string
  default = "dev"
}

locals {
  instance_type = var.environment == "prod" ? "t3.medium" : "t3.micro"
}
```

A conditional has three parts: `condition ? value_if_true : value_if_false`. The condition must be boolean, and the two results must have compatible types. A `count` of zero or one can make a resource optional, but disabling an already-created instance may destroy it.

## 5. Terraform Functions

Functions accept inputs and return a result. Try each in `terraform console` rather than creating infrastructure.

| Function | Example | Result / purpose |
|---|---|---|
| `coalesce` | `coalesce("", "dev")` | `"dev"` (first non-null, non-empty string) |
| `merge` | `merge({env="dev"}, {env="prod"})` | `{env="prod"}` (later key wins) |
| `concat` | `concat(["a"], ["b"])` | `["a", "b"]` (combine lists) |
| `join` | `join("-", ["app", "dev"])` | `"app-dev"` |
| `lower` / `upper` | `lower("DEV")` | `"dev"` |
| `can` | `can(regex("^[a-z]+$", "dev"))` | `true` (can expression evaluate?) |
| `try` | `try({}.missing, "default")` | `"default"` |
| `slice` | `slice(["a", "b", "c"], 0, 2)` | `["a", "b"]` (end index excluded) |
| `range` | `range(1, 4)` | `[1, 2, 3]` (stop excluded) |
| `jsonencode` | `jsonencode({enabled=true})` | JSON string |
| `jsondecode` | `jsondecode("{\"enabled\":true}")` | Terraform object |
| `file` | `file("${path.module}/message.txt")` | Contents of an existing UTF-8 file |
| `templatefile` | `templatefile("${path.module}/hello.tftpl", {name="DevOps"})` | Rendered template |

Use `coalescelist` to select a non-empty list. `merge` is shallow, so a later nested object replaces the earlier value at that key. `slice` is for list-like sequences; filter map entries with a `for` expression instead. `range` generates numeric sequences and has a size limit, so don't use it to generate an unbounded resource collection.

## 6. `for` Expressions

A `for` expression transforms a collection; unlike `for_each`, it does not itself create resources.

```hcl
locals {
  environments = ["Dev", "PROD", "Test"]
  names        = [for env in local.environments : lower(env)]
  by_name      = { for env in local.environments : lower(env) => "app-${lower(env)}" }
  non_prod     = [for env in local.names : env if env != "prod"]
}
```

A list uses square brackets. A map/object uses braces and `key => value`. The optional `if` filters the input collection.

## 7. Files, JSON and Templates

Keep long configuration scripts out of `main.tf`. For example, `file()` can load a cloud-init file and `templatefile()` can insert a hostname or application port. `jsonencode()` is useful when an AWS API expects JSON (for example an IAM policy or ECS container definition). Avoid building JSON by joining strings yourself.

```text
hello.tftpl:
Hello ${name}, welcome to ${environment}.
```

```hcl
locals {
  message = templatefile("${path.module}/hello.tftpl", {
    name        = "DevOps"
    environment = "dev"
  })
}
```

Files read by these functions need to exist before Terraform starts evaluating the configuration. Do not store credentials in the templates or commit a resulting secret-bearing plan/state file.

## 8. Dynamic Blocks

A `dynamic` block repeats nested configuration blocks inside a resource. This is useful for a variable number of security-group rules, for example.

```hcl
variable "allowed_ports" {
  type    = set(number)
  default = [80, 443]
}

# Example fragment: provide a real VPC ID before running this against AWS.
resource "aws_security_group" "web" {
  name   = "learning-web"
  vpc_id = var.vpc_id

  dynamic "ingress" {
    for_each = var.allowed_ports
    content {
      from_port   = ingress.value
      to_port     = ingress.value
      protocol    = "tcp"
      cidr_blocks = [var.allowed_cidr]
    }
  }
}
```

This fragment also needs a configured AWS provider and declared `vpc_id` and `allowed_cidr` inputs. Set `allowed_cidr` to an appropriate network. Only open ports that the application actually requires. For a real design, consider separate rules as individual resources, which can be easier to manage; don't mix those with inline rules for the same security group.

## 9. Dependencies and Lifecycle

Terraform derives most dependencies from references. `depends_on` is for a dependency that is not otherwise visible in your expressions. Avoid adding it everywhere because it can make plans more conservative.

A `lifecycle` block can change replacement behaviour:

- `create_before_destroy`: try to create the replacement first. Names, quotas and duplicate-resource restrictions can prevent this.
- `prevent_destroy`: reject a destructive plan while the resource block and rule remain in configuration; not an absolute protection if the block is removed.
- `ignore_changes`: allow explicitly selected attributes to be managed outside Terraform. Do not use it to hide unintended drift.

## 10. Terragrunt and Multi-Environment Configuration

Terragrunt is an additional tool that wraps Terraform/OpenTofu workflows. Teams often use it to reduce repeated backend/provider configuration and coordinate dependencies across stacks. Learn plain Terraform first. Environment isolation is possible using separate root modules, state keys and appropriate accounts without Terragrunt.

## Interview Questions

1. When would you choose `for_each` over `count`? When instances have stable, named identities and distinct configurations.
2. What is the difference between a `for` expression and `for_each`? The first produces a value; the second creates multiple managed resource/module instances.
3. Why use `templatefile` and `jsonencode`? To generate configuration in a maintainable way instead of stitching strings together manually.
4. Is `sensitive = true` enough to protect secrets? No; it primarily hides values from ordinary output, but they can still exist in state or plans.
5. How do you avoid breaking infrastructure when refactoring? Keep state addresses stable, use `moved` blocks where appropriate, and review a plan before applying.

## Revision Exercise

- [ ] Run the provider-free lab and inspect the resource addresses.
- [ ] Change a named environment, inspect the plan and predict the difference.
- [ ] Explain `count`, `for_each`, `for` and `dynamic` without reading your notes.
- [ ] Render JSON and a template using `terraform console`.

## References

- [Terraform meta-arguments](https://developer.hashicorp.com/terraform/language/meta-arguments)
- [Terraform functions](https://developer.hashicorp.com/terraform/language/functions)
- [Terraform expressions](https://developer.hashicorp.com/terraform/language/expressions)
- [Terraform dynamic blocks](https://developer.hashicorp.com/terraform/language/expressions/dynamic-blocks)
- [LocalStack documentation](https://docs.localstack.cloud/)
- [Terragrunt documentation](https://terragrunt.gruntwork.io/docs/)

This is a revision supplement mapped to the course's advanced lesson outline. It is not a transcription of the private lessons.
