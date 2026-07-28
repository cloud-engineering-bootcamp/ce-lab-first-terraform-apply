
# Terraform Workflow Commands

## Lab M4.01 – First Terraform Apply

**Name:** Hafiz Abdul Quddus
**Date:** 28 July 2026

---

## Overview

This document explains the complete Terraform workflow used to create, modify, inspect, and destroy an Amazon S3 bucket.

The workflow demonstrates the following Terraform commands:

```bash
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
terraform output
terraform show
terraform state list
terraform state show
terraform destroy
```

---

# Part 1: Project Setup

## Step 1: Create the Project Directory

Run the following commands:

```bash
mkdir terraform-first-apply
cd terraform-first-apply
git init
```

### Explanation

* `mkdir terraform-first-apply` creates a new directory for the Terraform project.
* `cd terraform-first-apply` moves into the project directory.
* `git init` initializes a local Git repository for version control.

This keeps all Terraform configuration files organized in a dedicated project directory.

---

## Step 2: Create the `.gitignore` File

Create a `.gitignore` file with the following command:

```bash
cat > .gitignore << 'EOF'
# Terraform state files
*.tfstate
*.tfstate.*

# Terraform working directory
.terraform/

# Terraform variable files that may contain sensitive data
*.tfvars

# Allow an example variables file to be committed
!terraform.tfvars.example

# Terraform crash logs
crash.log
crash.*.log

# Terraform plan files
*.tfplan
EOF
```

### Explanation

The `.gitignore` file prevents Terraform-generated files and potentially sensitive files from being committed to Git.

The following items should not normally be committed:

* `.terraform/` contains downloaded providers and modules.
* `*.tfstate` files contain the current state of the infrastructure and may include sensitive information.
* `*.tfvars` files may contain credentials or environment-specific values.
* `*.tfplan` files contain saved execution plans.
* Crash log files are generated when Terraform encounters an unexpected error.

> **Note:** The `.terraform.lock.hcl` file should normally be committed to Git because it records the exact provider versions used by the project.

---

# Part 2: Create an Amazon S3 Bucket

## Step 3: Create the Terraform Configuration

Create a file named `main.tf`:

```bash
nano main.tf
```

Add the following Terraform configuration:

```hcl
terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "lab_bucket" {
  bucket = "terraform-lab-bucket-hafiz-abdul-quddus-12345"

  tags = {
    Name        = "Terraform Lab Bucket"
    Environment = "Learning"
    Lab         = "M4.01"
    ManagedBy   = "Terraform"
  }
}

resource "aws_s3_bucket_versioning" "lab_bucket" {
  bucket = aws_s3_bucket.lab_bucket.id

  versioning_configuration {
    status = "Enabled"
  }
}

output "bucket_name" {
  description = "Name of the S3 bucket"
  value       = aws_s3_bucket.lab_bucket.id
}

output "bucket_arn" {
  description = "ARN of the S3 bucket"
  value       = aws_s3_bucket.lab_bucket.arn
}

output "bucket_region" {
  description = "AWS Region in which the S3 bucket was created"
  value       = "us-east-1"
}
```

### Explanation

The configuration contains the following components:

#### Terraform Block

The `terraform` block defines:

* The minimum supported Terraform version.
* The AWS provider source.
* The required AWS provider version.

#### AWS Provider

The provider block configures Terraform to deploy resources in:

```text
us-east-1
```

Terraform uses the AWS credentials configured in the local AWS CLI environment.

#### S3 Bucket Resource

The following resource creates the S3 bucket:

```hcl
resource "aws_s3_bucket" "lab_bucket"
```

The bucket name must be globally unique because Amazon S3 bucket names are shared across all AWS accounts and Regions.

#### S3 Versioning

The following resource enables object versioning:

```hcl
resource "aws_s3_bucket_versioning" "lab_bucket"
```

Versioning preserves multiple versions of an object when it is updated or deleted.

#### Tags

Tags are added to identify:

* The resource name.
* The environment.
* The lab number.
* Terraform as the management tool.

#### Outputs

The output blocks display the following information after deployment:

* S3 bucket name.
* S3 bucket ARN.
* AWS Region.

---

## Step 4: Initialize Terraform

Run:

```bash
terraform init
```

### Explanation

The `terraform init` command initializes the Terraform working directory.

It performs the following actions:

* Downloads the AWS provider.
* Creates the `.terraform/` directory.
* Creates or updates `.terraform.lock.hcl`.
* Prepares the directory for Terraform operations.

### Expected Result

Terraform should display a message similar to:

```text
Terraform has been successfully initialized!
```

---

## Step 5: Format the Terraform Configuration

Run:

```bash
terraform fmt
```

### Explanation

The `terraform fmt` command automatically formats Terraform configuration files according to Terraform's standard coding style.

It corrects:

* Indentation.
* Spacing.
* Alignment.
* General HCL formatting.

A consistently formatted configuration is easier to read, review, and maintain.

---

## Step 6: Validate the Configuration

Run:

```bash
terraform validate
```

### Explanation

The `terraform validate` command checks whether the Terraform configuration is syntactically correct and internally consistent.

It does not create or modify any AWS resources.

### Expected Result

```text
Success! The configuration is valid.
```

---

## Step 7: Preview the Infrastructure Changes

Run:

```bash
terraform plan
```

### Explanation

The `terraform plan` command compares the Terraform configuration with the current Terraform state and AWS infrastructure.

It displays the actions Terraform intends to perform without making any actual changes.

The plan should indicate that Terraform will create:

* One S3 bucket.
* One S3 bucket versioning configuration.

### Expected Plan Summary

```text
Plan: 2 to add, 0 to change, 0 to destroy.
```

The exact summary may vary depending on the provider version and current state.

---

## Step 8: Apply the Terraform Configuration

Run:

```bash
terraform apply
```

Terraform displays the execution plan and asks for confirmation.

Enter:

```text
yes
```

### Explanation

The `terraform apply` command creates the resources defined in the Terraform configuration.

After confirmation, Terraform:

1. Creates the S3 bucket.
2. Enables versioning.
3. Saves the infrastructure information in `terraform.tfstate`.
4. Displays the configured output values.

### Expected Result

```text
Apply complete! Resources: 2 added, 0 changed, 0 destroyed.
```

---

## Step 9: Verify the S3 Bucket in AWS

Verify the resource using either the AWS Management Console or AWS CLI.

### AWS Console Verification

1. Sign in to the AWS Management Console.
2. Open the **Amazon S3** service.
3. Locate the newly created bucket.
4. Open the bucket.
5. Select the **Properties** tab.
6. Confirm that **Bucket Versioning** is enabled.
7. Select the **Tags** tab.
8. Confirm that the Terraform-defined tags are present.

### AWS CLI Verification

Run:

```bash
aws s3api head-bucket \
  --bucket terraform-lab-bucket-hafiz-abdul-quddus-12345
```

Check versioning:

```bash
aws s3api get-bucket-versioning \
  --bucket terraform-lab-bucket-hafiz-abdul-quddus-12345
```

### Expected Versioning Output

```json
{
  "Status": "Enabled"
}
```

---

## Step 10: View Terraform Outputs

Run:

```bash
terraform output
```

### Explanation

The `terraform output` command displays the values defined in the Terraform output blocks.

Expected outputs include:

* `bucket_name`
* `bucket_arn`
* `bucket_region`

A specific output can also be displayed:

```bash
terraform output bucket_name
```

To display the outputs in JSON format, run:

```bash
terraform output -json
```

---

# Part 3: Modify the Infrastructure

## Step 11: Add Server-Side Encryption

Add the following resource to `main.tf`:

```hcl
resource "aws_s3_bucket_server_side_encryption_configuration" "lab_bucket" {
  bucket = aws_s3_bucket.lab_bucket.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}
```

### Explanation

This resource enables default server-side encryption for the S3 bucket.

The following encryption algorithm is used:

```text
AES256
```

This is Amazon S3-managed server-side encryption, also known as **SSE-S3**.

When new objects are uploaded to the bucket, Amazon S3 automatically encrypts them at rest.

The configuration references the bucket using:

```hcl
aws_s3_bucket.lab_bucket.id
```

This creates an implicit dependency, ensuring that the bucket exists before Terraform configures encryption.

---

## Step 12: Format and Validate the Updated Configuration

Run:

```bash
terraform fmt
terraform validate
```

### Explanation

After modifying a Terraform configuration:

* `terraform fmt` ensures the new code follows standard formatting.
* `terraform validate` confirms that the updated configuration is valid.

---

## Step 13: Review and Apply the Modification

Create a new execution plan:

```bash
terraform plan
```

### Explanation

Terraform compares the updated configuration with the existing state.

The plan should indicate that Terraform will add the S3 encryption configuration without recreating the bucket.

### Expected Plan Summary

```text
Plan: 1 to add, 0 to change, 0 to destroy.
```

Apply the change:

```bash
terraform apply
```

Enter the following when prompted:

```text
yes
```

### Expected Result

```text
Apply complete! Resources: 1 added, 0 changed, 0 destroyed.
```

---

## Step 14: Verify Bucket Encryption

Verify encryption with the AWS CLI:

```bash
aws s3api get-bucket-encryption \
  --bucket terraform-lab-bucket-hafiz-abdul-quddus-12345
```

### Expected Output

The output should show that the bucket uses the `AES256` encryption algorithm:

```json
{
  "ServerSideEncryptionConfiguration": {
    "Rules": [
      {
        "ApplyServerSideEncryptionByDefault": {
          "SSEAlgorithm": "AES256"
        }
      }
    ]
  }
}
```

Encryption can also be verified from the AWS Console under:

```text
Amazon S3 → Bucket → Properties → Default encryption
```

---

# Part 4: Explore Terraform State

## Step 15: Display the Current Terraform State

Run:

```bash
terraform show
```

### Explanation

The `terraform show` command displays the infrastructure information stored in the current Terraform state.

It shows:

* Resource attributes.
* Resource IDs.
* Dependencies.
* Output values.
* Current infrastructure configuration.

A JSON representation can be generated with:

```bash
terraform show -json
```

---

## Step 16: List Resources in the Terraform State

Run:

```bash
terraform state list
```

### Explanation

The `terraform state list` command displays the addresses of all resources managed by Terraform.

Expected resources include:

```text
aws_s3_bucket.lab_bucket
aws_s3_bucket_server_side_encryption_configuration.lab_bucket
aws_s3_bucket_versioning.lab_bucket
```

The exact order may vary.

---

## Step 17: Inspect a Specific Resource

Run:

```bash
terraform state show aws_s3_bucket.lab_bucket
```

### Explanation

The `terraform state show` command displays detailed state information for one managed resource.

It can show information such as:

* Bucket name.
* Bucket ARN.
* Resource ID.
* Tags.
* Region-related attributes.
* Resource configuration.

This command is useful when troubleshooting or inspecting a particular resource.

---

## Step 18: Inspect the Terraform State File

Run:

```bash
cat terraform.tfstate | jq .
```

Alternatively:

```bash
jq . terraform.tfstate
```

### Explanation

Terraform stores the current infrastructure mapping in the `terraform.tfstate` file.

The state file connects Terraform resource addresses to actual AWS resource IDs.

The `jq` command formats the JSON output so that it is easier to read.

The state file may contain:

* Resource IDs.
* Resource attributes.
* Resource dependencies.
* Output values.
* Provider information.
* Potentially sensitive data.

> **Security Warning:** The Terraform state file should not be committed to a public Git repository or shared publicly.

For team and production environments, Terraform state should normally be stored in a secure remote backend with appropriate access controls and state locking.

---

# Part 5: Cleanup

## Step 19: Preview Resource Destruction

Before deleting the infrastructure, run:

```bash
terraform plan -destroy
```

### Explanation

The `terraform plan -destroy` command previews which resources Terraform will delete.

It allows the destruction plan to be reviewed before any resources are removed.

The expected plan should show that Terraform will destroy the resources created during the lab.

---

## Step 20: Destroy the Terraform-Managed Resources

Run:

```bash
terraform destroy
```

Terraform displays the destruction plan and asks for confirmation.

Enter:

```text
yes
```

### Explanation

The `terraform destroy` command deletes all resources managed by the current Terraform configuration and state.

Terraform should remove:

* The S3 bucket encryption configuration.
* The S3 bucket versioning configuration.
* The S3 bucket.

### Expected Result

```text
Destroy complete! Resources: 3 destroyed.
```

> **Important:** An S3 bucket must be empty before it can be deleted. If objects or object versions were uploaded during testing, delete them before running `terraform destroy`.

---

## Step 21: Verify Resource Destruction

### AWS Console Verification

1. Open the AWS Management Console.
2. Navigate to Amazon S3.
3. Search for the lab bucket.
4. Confirm that the bucket no longer exists.

### AWS CLI Verification

Run:

```bash
aws s3api head-bucket \
  --bucket terraform-lab-bucket-hafiz-abdul-quddus-12345
```

After successful deletion, the command should return an error because the bucket no longer exists or is no longer accessible.

Check the Terraform state:

```bash
terraform state list
```

No managed resources should be displayed.

---

# Complete Terraform Workflow Summary

The standard Terraform workflow followed in this lab was:

```bash
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
terraform output
terraform show
terraform state list
terraform state show aws_s3_bucket.lab_bucket
terraform plan -destroy
terraform destroy
```

---

# Key Learning Outcomes

After completing this lab, I learned how to:

1. Create a Terraform project and initialize a Git repository.
2. Configure the AWS provider.
3. Define an Amazon S3 bucket using Terraform.
4. Enable S3 bucket versioning.
5. Add default server-side encryption.
6. Initialize a Terraform working directory.
7. Format and validate Terraform configuration files.
8. Preview infrastructure changes using `terraform plan`.
9. Create infrastructure using `terraform apply`.
10. View Terraform output values.
11. Inspect Terraform state and managed resources.
12. Modify existing infrastructure through Terraform.
13. Delete Terraform-managed resources safely.
14. Protect Terraform state files and sensitive variable files from Git.

---

# Final Project Structure

The project directory should contain files similar to the following:

```text
terraform-first-apply/
├── .git/
├── .gitignore
├── .terraform/
├── .terraform.lock.hcl
├── main.tf
└── terraform.tfstate
```

Files such as `.terraform/` and `terraform.tfstate` exist locally but must not be committed to the Git repository.

The main files that should be submitted are:

```text
terraform-first-apply/
├── .gitignore
├── .terraform.lock.hcl
├── main.tf
└── terraform-workflow.md
```

---

## Conclusion

This lab demonstrated the complete Terraform infrastructure lifecycle:

```text
Write → Initialize → Format → Validate → Plan → Apply → Verify → Modify → Inspect → Destroy
```

Terraform successfully created and managed an Amazon S3 bucket with versioning, tags, outputs, and server-side encryption. The resources were verified using both Terraform commands and AWS tools before being safely destroyed.
