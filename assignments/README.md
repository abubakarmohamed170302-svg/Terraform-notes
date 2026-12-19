# Terraform Final Assignments

These projects demonstrate practical Infrastructure as Code on AWS.

## Assignments

### 1. WordPress on AWS

Deploys an Ubuntu EC2 instance with:

- Apache
- PHP and required extensions
- MariaDB
- WordPress
- An EC2 security group
- Automated user data
- Random database credentials
- A public WordPress endpoint

[View Assignment 1](./01-wordpress-aws/README.md)

### 2. EC2 with Cloud-Init

Deploys an Ubuntu EC2 instance configured automatically with:

- NGINX
- A custom webpage
- Cloud-init package installation
- Service enablement and startup
- A completion marker for troubleshooting
- A public HTTP endpoint

[View Assignment 2](./02-ec2-cloud-init/README.md)

## Safe deployment workflow

Run each assignment from its own directory:

```bash
cp terraform.tfvars.example terraform.tfvars
terraform fmt -recursive
terraform init
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
```

After testing and taking screenshots:

```bash
terraform destroy
```

> These projects create chargeable AWS resources. Review the plan and destroy lab resources when finished.

## Evidence status

Both assignment configurations passed `terraform init -backend=false` and `terraform validate` in [GitHub Actions](https://github.com/abubakarmohamed170302-svg/Terraform-notes/actions/runs/50475404777). The WordPress bootstrap script also passed a shell syntax check. Both labs were then deployed and verified in AWS London on 19 December 2026. NGINX returned its custom webpage; WordPress reached its working administrator dashboard after disposable setup. The account's one-vCPU quota required `t2.micro` for both deployments. Destroy completed successfully for the two NGINX resources and three WordPress Terraform resources. Screenshots were captured privately; public copies require review/redaction.

