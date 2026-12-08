ContentSphere -- Infrastructure as Code (IaC) Deployment
Project Overview
ContentSphere is a sample content-platform infrastructure project built
to demonstrate Infrastructure as Code (IaC) on AWS. The infrastructure
is provisioned and managed using Terraform, and the same core
infrastructure is also represented through AWS CloudFormation and
AWS Cloud Development Kit (CDK).

The project demonstrates how cloud infrastructure can be defined as
code, deployed consistently, organized into reusable components,
monitored for configuration changes, and documented for version control.
Business Scenario
ABC Technologies is developing the ContentSphere platform and needs a
repeatable AWS environment for its application. Manually creating
networking, compute, security, and storage resources through the AWS
Management Console can be time-consuming and difficult to reproduce.

The project addresses this requirement by defining the infrastructure in
code. This makes deployments more consistent, easier to review, and
simpler to maintain.
Project Objectives
- Provision AWS infrastructure using Terraform.
- Define reusable Terraform modules for commonly used resources.
- Use input variables and outputs to make the configuration reusable.
- Store Terraform state remotely in an Amazon S3 bucket.
- Inspect Terraform state and understand how it represents deployed
  resources.
- Demonstrate infrastructure drift by making a manual AWS-side change
  and detecting it with Terraform.
- Create and deploy an equivalent infrastructure template using AWS
  CloudFormation.
- Create and deploy an AWS CDK application.
- Compare Terraform, CloudFormation, and AWS CDK.
- Maintain project configuration and documentation in a GitHub
  repository.
AWS Infrastructure
The project uses the following AWS resources:
  AWS resource                        Purpose
  Amazon VPC                          Provides an isolated virtual
network

  Public subnet                       Hosts the EC2 instance with public
connectivity

  Internet Gateway                    Enables internet connectivity for
the VPC

  Route table and route association   Directs subnet traffic through the
Internet Gateway

  Security group                      Controls inbound and outbound
instance traffic

  Amazon EC2                          Provides the Linux compute
environment

  Elastic IP                          Provides a static public IPv4
address
Amazon S3                           Provides object storage and the
Terraform remote-state location
Deployment region: us-east-1 (US East -- N. Virginia)
The Terraform, CloudFormation, and CDK implementations were deployed
as separate stacks/environments for the project. Review the AWS
resources and billing dashboard before leaving any resources running.

Terraform Implementation
Terraform is the primary IaC tool used in this project.

The Terraform configuration includes:
- AWS provider configuration and region selection.
- Input variables for configurable values.
- Output values for important resource information.
- Resource definitions for the VPC, subnet, networking, security
  group, EC2 instance, Elastic IP, and S3 bucket.
- Terraform plan and apply workflows to preview and create
  infrastructure.
- Terraform validation and formatting to check the configuration.
Typical workflow:
1. Initialize the working directory with terraform init.
2. Format configuration files with terraform fmt.
3. Validate the configuration with terraform validate.
4. Review proposed changes with terraform plan.
5. Deploy or update resources with terraform apply.
6. Inspect managed resources with Terraform state commands.
Terraform Modules
The Terraform configuration was organized into reusable modules:
modules/
├── ec2/
│   ├── main.tf
│   ├── variables.tf
│   └── outputs.tf
├── s3/
│   ├── main.tf
│   ├── variables.tf
│   └── outputs.tf
├── security-group/
│   ├── main.tf
│   ├── variables.tf
│   └── outputs.tf
└── vpc/
    ├── main.tf
    ├── variables.tf
    └── outputs.tf
Each module separates resource definitions, input variables, and
outputs. The root configuration calls these modules to build the
complete infrastructure.

Benefits of this modular structure include:
- Reusability across environments and projects.
- Easier maintenance and troubleshooting.
- Better organization of infrastructure code.
- Clear separation of responsibilities.
Terraform State Management
Terraform state records the resources Terraform manages and maps the
configuration to real AWS resources.

The project used Terraform state commands to inspect the deployed
infrastructure and understand resource attributes.

Useful commands:
terraform state list
terraform state show <resource-address>
terraform show
The state file can contain sensitive infrastructure details. It should
not be committed to a public Git repository.
Remote State Management
The Terraform state was migrated to an Amazon S3 bucket so that the
state is stored remotely rather than only on the local machine.

The backend configuration uses:
terraform {
  backend "s3" {
    bucket = "REPLACE_WITH_YOUR_STATE_BUCKET"
    key    = "terraform/terraform.tfstate"
    region = "us-east-1"
  }
}
Replace the bucket placeholder with the actual state bucket name in your
own environment. Do not publish account-specific bucket names or
sensitive state contents in a public repository.

The state migration was performed with:
terraform init -migrate-state
The S3 object was then checked to verify that the remote state file
existed.

Security note: For a production setup, restrict S3 access with IAM
permissions, enable bucket versioning and encryption, and consider state
locking supported by the chosen Terraform backend configuration. Never
commit credentials, private keys, .tfstate files, or secret variable
values.
Infrastructure Drift
Infrastructure drift occurs when the real infrastructure is changed
outside Terraform, causing it to differ from the configuration and
recorded state.

For this project, a tag was manually added to the S3 bucket through the
AWS Management Console. Running terraform plan detected the difference
between the declared configuration and the actual AWS resource.

Commands used:
terraform plan
terraform state show <resource-address>
This exercise demonstrated why infrastructure should be managed
consistently through IaC and why Terraform plans should be reviewed
before applying changes.
CloudFormation Implementation
AWS CloudFormation was used to define and deploy the ContentSphere
infrastructure through a YAML template.

Template location:
cloudformation/contentsphere-stack.yaml
The template defines resources such as the VPC, subnet, Internet
Gateway, route table, security group, EC2 instance, Elastic IP, and S3
bucket.

The template was validated and deployed as the CloudFormation stack:

ContentSphere-CloudFormation

The stack deployment completed successfully, and its outputs were
checked in the AWS Management Console.

Commands used:
aws cloudformation validate-template \
  --template-body file://cloudformation/contentsphere-stack.yaml

aws cloudformation describe-stacks \
  --stack-name ContentSphere-CloudFormation \
  --region us-east-1
AWS CDK Implementation
AWS CDK was used to define the ContentSphere infrastructure in
TypeScript. CDK allows infrastructure to be described using a
programming language and synthesizes the application into an AWS
CloudFormation template.

The CDK application is located in:
cdk/
The project was initialized with the TypeScript template. The stack
defines the networking, security, compute, Elastic IP, and S3 resources
using AWS CDK constructs.

The CDK stack name is:

ContentSphereCDKStack

The application was built, synthesized, reviewed, bootstrapped, and
deployed successfully.

Commands used:
npm install
npm run build
npx cdk synth
npx cdk diff
npx cdk bootstrap
npx cdk deploy
The CDK bootstrap process creates supporting resources in the AWS
account and region so CDK can publish and deploy assets.
Terraform, CloudFormation and CDK Comparison
  Feature           Terraform           AWS               AWS CDK
CloudFormation    
  Developed by      HashiCorp           AWS               AWS

  Main language     HCL                 YAML or JSON      TypeScript in this
project; other
supported languages
are available

  Approach          Declarative         Declarative       Infrastructure defined
with code and
synthesized to
CloudFormation

  Cloud support     Multiple cloud      AWS               AWS
providers                             

  State/lifecycle   Terraform state     Managed through   Deployed through
CloudFormation    CloudFormation stacks
stacks            

  Reusability       Modules             Nested stacks and Constructs and
template reuse    programming-language
abstractions

  Common commands   terraform plan,   AWS CLI and stack cdk synth,
terraform apply   operations        cdk diff,
cdk deploy

  Main strength     Multi-cloud support Native AWS        Programming-language
and provider        service           features and reusable
ecosystem           integration       constructs
Consideration     State and provider  AWS-specific      Requires programming
management are      templates         knowledge and
required                              synthesizes
CloudFormation
Summary
- Terraform is useful when managing infrastructure across multiple
  cloud providers and using a large provider ecosystem.
- CloudFormation provides native AWS infrastructure deployment and
  stack lifecycle management.
- AWS CDK is useful when developers prefer defining AWS
  infrastructure with familiar programming languages and reusable
  constructs.
Commands Used
Terraform
terraform init
terraform fmt -recursive
terraform validate
terraform plan
terraform apply
terraform state list
terraform state show <resource-address>
terraform show
terraform init -migrate-state
AWS CLI and CloudFormation
aws sts get-caller-identity
aws cloudformation validate-template \
  --template-body file://cloudformation/contentsphere-stack.yaml
aws cloudformation describe-stacks \
  --stack-name ContentSphere-CloudFormation \
  --region us-east-1
AWS CDK
cd cdk
npm install
npm run build
npx cdk synth
npx cdk diff
npx cdk bootstrap
npx cdk deploy
Folder Structure
The main project layout is:
terraform-infrastructure/
├── cloudformation/
│   └── contentsphere-stack.yaml
├── cdk/
│   ├── bin/
│   ├── lib/
│   ├── package.json
│   └── tsconfig.json
├── modules/
│   ├── ec2/
│   ├── s3/
│   ├── security-group/
│   └── vpc/
├── main.tf
├── provider.tf
├── variables.tf
├── terraform.tfvars
├── output.tf
└── README.md
The exact generated files inside the cdk/ directory may vary with the
CDK project initialization and subsequent changes.
Challenges Faced
- Organizing the initial Terraform configuration into reusable
  modules.
- Passing variables and outputs between the root configuration and
  modules.
- Migrating the Terraform state from local storage to an S3 backend.
- Understanding Terraform state and identifying resources managed by
  Terraform.
- Detecting configuration differences after a manual AWS-side change.
- Validating and deploying the CloudFormation YAML template.
- Initializing, bootstrapping, synthesizing, and deploying the CDK
  TypeScript application.
- Reviewing deployment plans and outputs to verify that resources were
  created successfully.
Learning Outcomes
Through this project, the following practical skills were developed:
- Writing and managing AWS infrastructure using Terraform.
- Using Terraform variables, outputs, modules, and state commands.
- Configuring an S3 remote backend for Terraform state.
- Understanding and detecting infrastructure drift.
- Defining AWS infrastructure using CloudFormation YAML.
- Creating and deploying AWS infrastructure using CDK and TypeScript.
- Comparing different Infrastructure as Code tools.
- Using AWS CLI to validate templates and inspect deployments.
- Following a structured workflow for infrastructure deployment and
  documentation.
Project Verification
Before submitting the repository, verify that it contains:
- [ ] Terraform root configuration and module files.
- [ ] CloudFormation YAML template.
- [ ] AWS CDK TypeScript project.
- [ ] This README file.
- [ ] Project report and required screenshots (if requested by the
  assignment).
Security and Repository Notes
- Do not commit AWS access keys, secret keys, private keys, passwords,
  or credentials.
- Do not commit Terraform state files (*.tfstate) or local state
  backups.
- Do not commit .terraform/ provider cache directories.
- Keep personal IP addresses and account-specific details out of
  public documentation.
- Use a .gitignore file to exclude local Terraform and CDK build
  artifacts where appropriate.
- Review AWS resources and billing after completing the project. Stop
  or remove resources that are no longer required, taking care not to
  delete resources needed for assessment.
Project: ContentSphere -- Infrastructure as Code Deployment
Deployment region: us-east-1
Tools: Terraform, AWS CLI, Amazon EC2, Amazon VPC, Amazon S3, AWS
CloudFormation, AWS CDK, TypeScript
