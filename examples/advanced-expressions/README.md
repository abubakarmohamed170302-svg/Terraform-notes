# Advanced Expressions Lab

A local practice example for `count`, `for_each`, `for` expressions, conditionals, `merge`, `jsonencode` and `templatefile`. It uses only Terraform's built-in `terraform_data` resource, so it does not create cloud resources or require AWS credentials.

## Run the lab

```bash
terraform version
terraform fmt -check
terraform init
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
terraform output
terraform state list
```

Expected: one worker and three named environment resources are recorded in local state. Then change the environment and inspect the proposed plan:

```bash
terraform plan -var='environment=prod'
```

Expected: the plan adds two worker instances and updates the derived output values. There is no need to apply the second plan unless you want to experiment.

```bash
terraform console
```

Try `coalesce("", "dev")`, `range(1, 4)` and `slice(["a", "b", "c"], 0, 2)`, then enter `exit`.

## Cleanup

```bash
terraform destroy
```

Do not commit `.terraform/`, state or plan files. The example is written for Terraform 1.10 or later. Runtime verification is pending until the CLI is available.
