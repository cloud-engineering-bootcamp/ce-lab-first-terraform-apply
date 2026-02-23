terraform {
  required_version = ">= 1.5"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.70"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "my_first_lab_bucket" {
  bucket = "ironhack-maryam-lab-2026-unique-12345"

  force_destroy = true

  tags = {
    Name        = "My First Terraform Bucket"
    Environment = "Learning"
    Lab         = "M4.01"
    Owner       = "Maryam"
    ManagedBy   = "Terraform"
  }
}

resource "aws_s3_bucket_versioning" "my_first_lab_bucket_versioning" {
  bucket = aws_s3_bucket.my_first_lab_bucket.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "my_first_lab_bucket_encryption" {
  bucket = aws_s3_bucket.my_first_lab_bucket.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

output "bucket_name" {
  description = "Name of the created S3 bucket"
  value       = aws_s3_bucket.my_first_lab_bucket.bucket
}

output "bucket_arn" {
  description = "ARN of the created S3 bucket"
  value       = aws_s3_bucket.my_first_lab_bucket.arn
}

output "bucket_region" {
  description = "Region where the bucket is created"
  value       = aws_s3_bucket.my_first_lab_bucket.region
}

output "bucket_id" {
  description = "Bucket ID (usually same as bucket name)"
  value       = aws_s3_bucket.my_first_lab_bucket.id
}
