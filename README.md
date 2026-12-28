# Part 3: Safe AWS Resource Import with Terraform Query and Terragrunt

This lab accompanies the article *"Stop Blindly Importing AWS Resources: A Safer Approach with Terraform Query and Terragrunt"*.

It compares three native Terraform import workflows on a small, low-cost brownfield AWS setup (`us-west-2`), then organizes the verified resources into isolated **Terragrunt v1.2.4** units.

## Security Notice

All AWS account IDs and resource IDs in this repository are **anonymized placeholders**. Before running `plan` or `apply`, replace them locally with your own lab identifiers.

For security, **never commit**:

- Terraform state files (`*.tfstate`) or backups
- Terraform and Terragrunt working directories (`.terraform/`, `.terragrunt-cache/`)
- AWS credentials, access keys, or other sensitive information
- Unreviewed generated configuration files (`discovered.tf`, `generated_*.tf`)

**Important:** AWS account IDs, ARNs, and resource IDs are not inherently secrets, but they should be anonymized in public examples when they identify your environment.

## Prerequisites

- AWS CLI **v2.32.0+** (tested with `v2.43.3`) using `aws login` temporary credentials (no root access keys)
- A dedicated IAM user with MFA and least-privilege read permissions:
  - `ec2:DescribeVpcs`, `ec2:DescribeVpcAttribute`, `ec2:DescribeSecurityGroups`
  - `ec2:DescribeSecurityGroupRules` (required for Test 2)
  - `ec2:DescribeNetworkAcls`, `ec2:DescribeRouteTables` (required for `terraform query -generate-config-out` in Test 3)
- Terraform **v1.13.3** for Tests 1 & 2, and **v1.17.3** for `terraform query` in Test 3
- Terragrunt **v1.2.4** for state isolation and dependency management
- AWS Provider **`hashicorp/aws` v6.75.0** (configured with `~> 6.0`)
  
## Folder Structure

```text
terraform-aws-import-lab/
├── .gitignore
├── terraform-query-test/
│   ├── providers.tf
│   └── discovery.tfquery.hcl
└── terragrunt-import-lab/
    ├── root.hcl
    ├── vpc/
    │   ├── main.tf
    │   ├── import.tf
    │   └── terragrunt.hcl
    └── security-group/
        ├── main.tf
        ├── import.tf
        └── terragrunt.hcl

```
## Quick Verification Steps

### 1. Authenticate with AWS

Authenticate using your dedicated lab profile:

```powershell
aws login --profile terraform-import-lab
aws sts get-caller-identity --profile terraform-import-lab --region us-west-2
```

For cross-device authentication, use `aws login --remote`.

### 2. Run Read-Only Discovery

Navigate to the discovery directory:

```powershell
cd terraform-query-test
terraform init
terraform query
```

This command discovers existing AWS resources without importing them into Terraform state.

**Important:** Review any generated configuration before considering an import. Do not run `terraform apply` on unreviewed generated HCL.

### 3. Import Resources with Terragrunt

Before proceeding:

- Replace the anonymized resource IDs in each `import.tf` with your own lab IDs.
- Ensure Terraform and Terragrunt are available in your system `PATH`.
- Verify that the existing AWS resources match the declared configurations.

Import the VPC first:

```powershell
cd ..\terragrunt-import-lab\vpc

terragrunt plan
terragrunt apply
```

Review the plan before approving the import.

Next, import the Security Group and its outbound rule:

```powershell
cd ..\security-group

terragrunt plan
terragrunt apply
```

Again, confirm that the plan contains only the intended imports.

Finally, verify both units:

```powershell
cd ..

terragrunt run --all plan
```

Expected result for both units:

```text
No changes. Your infrastructure matches the configuration.
```

## Cleanup

This lab uses a custom VPC, a Security Group, and its outbound rule, without EC2 instances or NAT Gateways.

These resources do not incur EC2 instance or NAT Gateway charges. However, always check for other AWS resources and associated costs before concluding that the environment is free of charges.

**Important:** Remove lab resources only after confirming that they are not used by other workloads. Review the Terraform plan carefully before approving any destruction.
