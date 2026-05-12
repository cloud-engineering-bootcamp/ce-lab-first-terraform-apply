# Terraform Workflow Documentation

**Lab:** M4.01 - First Terraform Apply  
**Student:** Eric Borba  
**Terraform Version:** 1.14.9  
**AWS Provider:** hashicorp/aws 6.44.0  
**Region:** us-east-1

---

## Overview

This document describes each command executed during the lab, what it does, what output was produced, and what was observed.

---

## Step 1 — `terraform init`

```bash
terraform init
```

**Purpose:** Initializes the working directory. Downloads and installs the required provider plugins and prepares the backend.

**What happened:**
- Terraform read the `required_providers` block in `main.tf` and downloaded `hashicorp/aws` v6.44.0 into `.terraform/providers/`.
- A `.terraform.lock.hcl` file was created, locking the provider version and its checksums for reproducibility.
- No AWS API calls were made at this stage.

**Screenshot:** [01-terraform-init.png](screenshots/01-terraform-init.png)

---

## Step 2 — `terraform plan`

```bash
terraform plan
```

**Purpose:** Generates an execution plan. Compares the desired state (configuration) against the current state (tfstate) and shows what changes will be made — without applying them.

**What happened:**  
Terraform determined that 3 resources needed to be created (state was empty):

| Resource | Action |
|---|---|
| `aws_s3_bucket.lab_bucket` | create |
| `aws_s3_bucket_versioning.lab_bucket` | create |
| `aws_s3_bucket_server_side_encryption_configuration.lab_bucket` | create |

**Key observation:** Terraform inferred the dependency order automatically — the versioning and encryption resources reference `aws_s3_bucket.lab_bucket.id`, so Terraform knows to create the bucket first.

**Screenshot:** [02-terraform-plan.png](screenshots/02-terraform-plan.png)

---

## Step 3 — `terraform apply`

```bash
terraform apply
```

**Purpose:** Executes the plan and provisions the resources in AWS. Prompts for confirmation before making changes.

**What happened:**
- Confirmed with `yes` when prompted.
- Terraform created the 3 resources in dependency order.
- The local `terraform.tfstate` file was written with the full resource attributes.
- Outputs were printed to the terminal upon completion.

**Outputs produced:**

| Output | Value |
|---|---|
| `bucket_name` | `terraform-lab-bucket-eric-borba` |
| `bucket_arn` | `arn:aws:s3:::terraform-lab-bucket-eric-borba` |
| `bucket_region` | `us-east-1` |

**Screenshot:** [03-terraform-apply-success.png](screenshots/03-terraform-apply-success.png)

---

## Step 4 — AWS Console Verification

Navigated to the S3 console in the AWS Management Console to verify the bucket was successfully created.

**Confirmed attributes:**
- Bucket name: `terraform-lab-bucket-eric-borba`
- Region: `us-east-1`
- Versioning: Enabled
- Default encryption: SSE-S3 (AES256)

**Screenshot:** [04-s3-console-verification.png](screenshots/04-s3-console-verification.png)

---

## Step 5 — `terraform output`

```bash
terraform output
```

**Purpose:** Reads and displays all declared output values from the current state file, without making any API calls.

**What happened:** Terraform printed the three outputs (`bucket_name`, `bucket_arn`, `bucket_region`) by reading `terraform.tfstate` locally.

**Screenshot:** [05-terraform-outputs.png](screenshots/05-terraform-outputs.png)

---

## Step 6 — State Inspection

### `terraform state list`

```bash
terraform state list
```

**Purpose:** Lists all resources currently tracked in the state file.

**Output:**
```
aws_s3_bucket.lab_bucket
aws_s3_bucket_server_side_encryption_configuration.lab_bucket
aws_s3_bucket_versioning.lab_bucket
```

**Screenshot:** [terraform-statelist.png](screenshots/terraform-statelist.png)

---

### `terraform state show`

```bash
terraform state show aws_s3_bucket.lab_bucket
```

**Purpose:** Displays all attributes of a specific resource as recorded in the state file.

**Key attributes observed:**
- `arn`: `arn:aws:s3:::terraform-lab-bucket-eric-borba`
- `bucket_regional_domain_name`: `terraform-lab-bucket-eric-borba.s3.us-east-1.amazonaws.com`
- `hosted_zone_id`: `Z3AQBSTGFYJSTF`
- `versioning[0].enabled`: `true`
- `server_side_encryption_configuration[0].rule[0].apply_server_side_encryption_by_default[0].sse_algorithm`: `AES256`

**Screenshot:** [terraform-state-show.png](screenshots/terraform-state-show.png)

---

### `terraform show`

```bash
terraform show
```

**Purpose:** Displays the full human-readable representation of the entire state (all resources and outputs).

**Screenshot:** [terraform-show.png](screenshots/terraform-show.png)

---

## Step 7 — `terraform destroy`

```bash
terraform destroy
```

**Purpose:** Destroys all resources managed by the current configuration. Prompts for confirmation before making any changes.

**What happened:**
- Confirmed with `yes` when prompted.
- Terraform destroyed resources in reverse dependency order:
  1. `aws_s3_bucket_versioning.lab_bucket`
  2. `aws_s3_bucket_server_side_encryption_configuration.lab_bucket`
  3. `aws_s3_bucket.lab_bucket`
- The `terraform.tfstate` file was updated — `resources` array is now empty.
- A `terraform.tfstate.backup` was created preserving the pre-destroy state.

**Screenshot:** [06-terraform-destroy.png](screenshots/06-terraform-destroy.png)

---

## Command Summary

| # | Command | Purpose | Side Effects |
|---|---|---|---|
| 1 | `terraform init` | Initialize directory, download providers | Creates `.terraform/`, `.terraform.lock.hcl` |
| 2 | `terraform plan` | Preview changes | Read-only, no AWS changes |
| 3 | `terraform apply` | Provision resources | Creates AWS resources, writes `terraform.tfstate` |
| 4 | `terraform output` | Display outputs | Read-only |
| 5 | `terraform state list` | List tracked resources | Read-only |
| 6 | `terraform state show` | Inspect resource attributes | Read-only |
| 7 | `terraform show` | Show full state | Read-only |
| 8 | `terraform destroy` | Destroy all resources | Deletes AWS resources, updates `terraform.tfstate` |
