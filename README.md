# ContentSphere-Terraform-Infrastructure

**Infrastructure as Code Deployment and Automation using Terraform for ContentSphere**

| | |
|---|---|
| **Student Name** | Devendra Ghanekar |
| **Batch Code** | Jun2026-A529 |
| **Institute** | IT Vedant |
| **Course** | DevOps With AWS |
| **AWS Region** | us-east-1 |
| **Environment** | dev |

---

## 1. Project Overview

This project automates the AWS infrastructure of an internal platform called **ContentSphere** using Infrastructure as Code (IaC). Terraform is used to create a VPC, subnet, Internet Gateway, route table, security group, EC2 instance, Elastic IP and S3 bucket. The code is then split into reusable modules, the state is stored remotely in Amazon S3, and the same infrastructure is also built with **AWS CloudFormation** and **AWS CDK**.

## 2. Business Scenario

I have joined ABC Technologies as a Junior DevOps Engineer. The team building ContentSphere needs a consistent and repeatable AWS environment, but infrastructure is currently created manually, which is slow and error-prone. My job is to automate provisioning with Terraform, create reusable modules, configure remote state, manage the lifecycle, and demonstrate CloudFormation and CDK as alternatives.

## 3. Project Objectives

- Understand Infrastructure as Code concepts.
- Install and configure Terraform and AWS CLI.
- Provision AWS resources using Terraform with variables and outputs.
- Manage the infrastructure lifecycle (create, modify, update, destroy).
- Create reusable Terraform modules and deploy using them.
- Deploy the ContentSphere web page on EC2.
- Configure remote state in S3 and practise state commands.
- Identify infrastructure drift.
- Build the same infrastructure with CloudFormation and CDK and compare all three tools.
- Use Git and GitHub and document the project.

## 4. AWS Infrastructure

| Resource | Terraform type | Purpose |
|---|---|---|
| VPC | `aws_vpc` | Private network `10.0.0.0/16` |
| Subnet | `aws_subnet` | Public subnet `10.0.1.0/24` |
| Internet Gateway | `aws_internet_gateway` | Internet access for the VPC |
| Route Table | `aws_route_table` | Routes `0.0.0.0/0` to the Internet Gateway |
| Security Group | `aws_security_group` | Allows HTTP (80) and SSH (22) |
| EC2 Instance | `aws_instance` | Web server running Apache |
| Elastic IP | `aws_eip` | Fixed public IP for the server |
| S3 Bucket | `aws_s3_bucket` | Storage for ContentSphere content |

## 5. Terraform Implementation

**Prerequisites:** Terraform (>= 1.5), AWS CLI, an AWS account and an IAM user with required permissions.

```bash
aws configure                 # access key, secret key, region us-east-1
aws sts get-caller-identity   # verify credentials
terraform -version
```

**Variables** are defined in `variables.tf` (region, project name, environment, student name, batch code, CIDR blocks, instance type, SSH CIDR, bucket name). Copy the example file and fill in your values:

```bash
cp terraform.tfvars.example terraform.tfvars
```

**Lifecycle commands**

```bash
terraform init       # download provider
terraform fmt        # format code
terraform validate   # check syntax
terraform plan       # preview changes
terraform apply      # create / update resources
terraform output     # show outputs (website_url, instance_public_ip ...)
terraform destroy    # delete everything
```

**Website:** the EC2 module installs Apache with `user_data` and creates a page showing the project title, student name, batch code, AWS region, environment and the message **"Infrastructure Provisioned using Terraform"**. Open it with:

```bash
terraform output website_url
```

## 6. Terraform Modules

| Module | Contains | Outputs |
|---|---|---|
| `modules/vpc` | VPC, subnet, Internet Gateway, route table, association | `vpc_id`, `subnet_id` |
| `modules/security-group` | Security group with HTTP and SSH rules | `sg_id` |
| `modules/ec2` | EC2 instance, Elastic IP, web page user data | `instance_id`, `public_ip` |
| `modules/s3` | S3 bucket, versioning, public access block | `bucket_name`, `bucket_arn` |

The root `main.tf` calls all four modules and passes the output of one module as input to the next (for example `module.vpc.vpc_id` goes to the security group module).

## 7. Terraform State Management

The state file maps the code to real AWS resources. Only state commands are used; the file is never edited by hand.

```bash
terraform state list
terraform state show module.ec2.aws_instance.web
terraform show
terraform state pull
terraform state mv <old> <new>
terraform state rm <resource>
terraform import <resource> <id>
```

## 8. Remote State Management

State is stored in an S3 bucket (versioned, encrypted, private) so it is safe, shared and recoverable.

```bash
# create the state bucket once (outside Terraform)
aws s3api create-bucket --bucket contentsphere-tfstate-<unique-suffix> --region us-east-1
aws s3api put-bucket-versioning --bucket contentsphere-tfstate-<unique-suffix> \
  --versioning-configuration Status=Enabled
aws s3api put-bucket-encryption --bucket contentsphere-tfstate-<unique-suffix> \
  --server-side-encryption-configuration \
  '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'
```

Backend block in `provider.tf`:

```hcl
terraform {
  backend "s3" {
    bucket       = "contentsphere-tfstate-<unique-suffix>"
    key          = "contentsphere/dev/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
```

Then migrate the state:

```bash
terraform init -migrate-state
```

> `use_lockfile` needs Terraform 1.10 or newer. On older versions use a DynamoDB table (`dynamodb_table`) for locking.

## 9. Infrastructure Drift

Drift means a resource was changed outside Terraform.

```bash
# 1. change something manually
aws ec2 create-tags --resources <INSTANCE_ID> --tags Key=Environment,Value=manual-change

# 2. detect it
terraform plan

# 3. fix it (revert to the code) or accept it
terraform apply
terraform apply -refresh-only
```

## 10. CloudFormation Implementation

Template: `cloudformation/contentsphere-stack.yaml` (VPC, subnet, Internet Gateway, route table, security group, EC2, Elastic IP, S3 bucket).

```bash
aws cloudformation validate-template --template-body file://cloudformation/contentsphere-stack.yaml
aws cloudformation create-stack --stack-name contentsphere-stack \
  --template-body file://cloudformation/contentsphere-stack.yaml
aws cloudformation wait stack-create-complete --stack-name contentsphere-stack
aws cloudformation describe-stack-resources --stack-name contentsphere-stack
aws cloudformation delete-stack --stack-name contentsphere-stack
```

## 11. AWS CDK Implementation

A Python CDK app in the `cdk/` folder creates the same resources (VPC with public subnet, security group, EC2, Elastic IP, S3 bucket).

```bash
cd cdk
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
cdk bootstrap     # once per account and region
cdk synth
cdk diff
cdk deploy
cdk destroy
```

## 12. Terraform, CloudFormation and CDK Comparison

| Feature | Terraform | CloudFormation | AWS CDK |
|---|---|---|---|
| Language | HCL | YAML / JSON | Python, TypeScript, Java, C#, Go |
| Cloud support | Multi-cloud | AWS only | AWS only |
| State | State file (local / S3) | Managed by AWS | Managed by AWS (via CloudFormation) |
| Preview changes | `terraform plan` | Change sets | `cdk diff` |
| Reusability | Modules | Nested stacks | Constructs |
| Rollback | Manual fix and re-apply | Automatic | Automatic |
| Best for | Multi-cloud, team workflows | AWS-native, simple stacks | Developers who prefer code |

## 13. Commands Used

| Area | Commands |
|---|---|
| Setup | `terraform -version`, `aws --version`, `aws configure`, `aws sts get-caller-identity` |
| Lifecycle | `terraform init`, `fmt`, `validate`, `plan`, `apply`, `destroy` |
| Outputs | `terraform output` |
| State | `terraform state list`, `state show`, `state pull`, `state mv`, `state rm`, `show` |
| Remote state | `aws s3api create-bucket`, `terraform init -migrate-state` |
| Drift | `aws ec2 create-tags`, `terraform plan`, `terraform apply` |
| CloudFormation | `validate-template`, `create-stack`, `describe-stacks`, `delete-stack` |
| CDK | `cdk init`, `bootstrap`, `synth`, `diff`, `deploy`, `destroy` |
| Git | `git init`, `add`, `commit`, `checkout -b`, `merge`, `remote add`, `push` |

## 14. Folder Structure

```
ContentSphere-Terraform-Infrastructure/
|-- README.md
|-- .gitignore
|-- provider.tf
|-- main.tf
|-- variables.tf
|-- outputs.tf
|-- terraform.tfvars.example
|
|-- modules/
|   |-- vpc/
|   |-- security-group/
|   |-- ec2/
|   |-- s3/
|
|-- cloudformation/
|   |-- contentsphere-stack.yaml
|
|-- cdk/
|   |-- app.py
|   |-- cdk.json
|   |-- requirements.txt
|   |-- cdk/cdk_stack.py
|
|-- screenshots/
|   |-- terraform-setup.png
|   |-- aws-infrastructure.png
|   |-- terraform-plan.png
|   |-- terraform-apply.png
|   |-- website.png
|   |-- terraform-modules.png
|   |-- remote-state.png
|   |-- cloudformation.png
|   |-- cdk.png
|   |-- github.png
|
|-- documentation/
    |-- Project_Report.pdf
```

## 15. Challenges Faced

- **S3 bucket name already taken:** bucket names are global, so a unique suffix was added.
- **State bucket must exist before `terraform init`:** it was created first with AWS CLI.
- **Website not opening:** port 80 was missing in the security group; after adding it and waiting for user data to finish, the page opened.
- **AMI ID differs by region:** an `aws_ami` data source was used instead of a hard-coded ID.
- **Module errors:** each module needs its own `variables.tf` and `outputs.tf`, and values must be passed from the root module.
- **CDK deploy failed before bootstrap:** `cdk bootstrap` was run once.
- **Name conflicts between tools:** one environment was destroyed before creating the next.

## 16. Learning Outcomes

- Understood Infrastructure as Code and the benefits of automation.
- Installed and configured Terraform and AWS CLI.
- Provisioned VPC, subnet, IGW, route table, security group, EC2, Elastic IP and S3 with Terraform.
- Used variables, outputs and reusable modules.
- Managed the full Terraform lifecycle.
- Configured remote state in S3 and used state commands.
- Identified infrastructure drift.
- Built the same infrastructure with CloudFormation and CDK and compared the tools.
- Used Git and GitHub for version control and documentation.

---

### Security Note

No AWS access keys, secret keys, passwords, `.pem` files, `terraform.tfvars` or state files are pushed to GitHub (see `.gitignore`). Only `terraform.tfvars.example` is committed. Run `terraform destroy` after evaluation to avoid AWS charges.
