# Lab M4.01 - First Terraform Apply — Solution

**Student:** Eric Borba  
**Course:** Cloud Engineering Bootcamp - Week 4  
**Module:** Infrastructure as Code with Terraform  
**Terraform Version:** 1.14.9  
**AWS Provider Version:** hashicorp/aws 6.44.0  
**Region:** us-east-1

---

## Terraform Configuration (`main.tf`)

The configuration provisions an S3 bucket with versioning and server-side encryption enabled.

```hcl
provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "lab_bucket" {
  bucket = "terraform-lab-bucket-eric-borba"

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

resource "aws_s3_bucket_server_side_encryption_configuration" "lab_bucket" {
  bucket = aws_s3_bucket.lab_bucket.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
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
  description = "Region of the S3 bucket"
  value       = aws_s3_bucket.lab_bucket.region
}
```

---

## Terraform Workflow

The full step-by-step workflow documentation (commands, outputs, observations, and screenshots) is in [terraform-workflow.md](terraform-workflow.md).

---

## Findings and Key Learnings

### Terraform State
- The `terraform.tfstate` file is the source of truth for what Terraform believes exists in the cloud. After `destroy`, the state file contains an empty `resources` array.
- The `.backup` file (`terraform.tfstate.backup`) preserves the previous state snapshot — useful for recovery.
- State is stored locally by default but should use remote backends (e.g., S3 + DynamoDB) in team environments.

### Resource Dependencies
- Terraform automatically inferred the dependency graph from the `bucket` attribute references. The versioning and encryption resources depend on `aws_s3_bucket.lab_bucket`, so they were created after and destroyed before the bucket.

### Provider Lock File
- `.terraform.lock.hcl` pins the provider version (`hashicorp/aws 6.44.0`) and its checksums. This ensures reproducible runs across machines and should be committed to version control.

### Idempotency
- Running `terraform apply` a second time (without changes) produces a no-op plan — Terraform compares desired state (config) against actual state (tfstate) and finds no drift.

### S3 Bucket Configuration Best Practices Applied
- **Versioning enabled** — protects against accidental deletion or overwrite of objects.
- **AES256 server-side encryption** — encrypts all objects at rest without additional cost.
- **Tags** — facilitate cost allocation, resource identification, and lifecycle management.

---

## Resource Summary

| Resource | Type | Name | Region |
|---|---|---|---|
| S3 Bucket | `aws_s3_bucket` | `terraform-lab-bucket-eric-borba` | `us-east-1` |
| Versioning | `aws_s3_bucket_versioning` | attached to bucket above | `us-east-1` |
| Encryption | `aws_s3_bucket_server_side_encryption_configuration` | attached to bucket above | `us-east-1` |

**Status:** All resources successfully destroyed after lab completion.
