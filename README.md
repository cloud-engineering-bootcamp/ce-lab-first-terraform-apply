# Lab M4.01 - First Terraform Apply

**Course:** Cloud Engineering Bootcamp - Week 4  
**Module:** Infrastructure as Code with Terraform  
**Lab Type:** Individual  
**Estimated Time:** 45-60 minutes
**Date Completed:** February 23, 2026

---

## 📋 Overview

In this lab, I created my first AWS S3 bucket using Terraform, followed the full Terraform workflow (init → validate → plan → apply → output → destroy), added best practices like versioning and server-side encryption, and documented the entire process.

## 🎯 Learning Objectives

- Set up first Terraform project
- Write basic Terraform configuration  
- Execute terraform workflow commands
- Create AWS S3 bucket with Terraform
- Understand Terraform state
- Destroy resources safely



## What I Did
- Cloned the repository and set up the project structure
- Created and configured `.gitignore`
- Wrote `main.tf` to create an S3 bucket with:
  - Unique bucket name: `ironhack-maryam-lab-2026-unique-12345`
  - Tags for identification
  - `force_destroy = true` (for easy cleanup in lab)
  - Versioning enabled
  - Server-side encryption (AES256) enabled
- Executed the Terraform workflow:
  - `terraform init` → downloaded AWS provider v5.100.0
  - `terraform validate` → configuration is valid
  - `terraform plan` → showed resources to be created/updated
  - `terraform apply` → successfully created bucket + versioning + encryption
  - Verified in AWS S3 Console (versioning & encryption active)
  - Viewed outputs with `terraform output`
  - Cleaned up with `terraform destroy`

## Key Findings & Learnings
- Bucket names must be **globally unique** across all AWS accounts
- `terraform plan` is great for previewing changes before applying
- Adding versioning protects against accidental deletions
- Server-side encryption (AES256) is a simple security best practice
- Always destroy resources after the lab to avoid unexpected costs
- Terraform state file (`terraform.tfstate`) tracks real infrastructure

**All resources were destroyed at the end of the lab.**

## Extra Credit Ideas (if applicable)
- Added `force_destroy = true` for safe lab cleanup
- Implemented both versioning and default encryption
- Used meaningful tags and outputs


## 📁 Repository Structure

```
ce-lab-first-terraform-apply/
├── README.md
├── main.tf
├── .gitignore
├── screenshots/
│   ├── 01-terraform-init.png
│   ├── 02-terraform-plan.png
│   ├── 03-terraform-apply-success.png
│   ├── 04-s3-console-verification.png
│   ├── 05-terraform-outputs.png
│   └── 06-terraform-destroy.png
└── terraform-workflow.md
```

## 🚀 Getting Started

1. Clone this repository
2. Follow lab instructions from course materials
3. Create `.gitignore` file
4. Write Terraform configuration
5. Execute terraform init → plan → apply
6. Document your workflow
7. Destroy resources when done

## ✅ Submission Requirements

- **main.tf** with S3 bucket configuration
- **terraform-workflow.md** documenting each command
- **Screenshots** of each terraform command
- **README.md** updated with your findings

## 🎯 Grading Criteria (100 points)

- Terraform Configuration: 30pts
- Terraform Workflow: 25pts  
- Documentation: 25pts
- Git Practices: 10pts
- Extra Credit: 10pts

## 📚 Resources

- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [Terraform Workflow](https://developer.hashicorp.com/terraform/intro/core-workflow)

---

**Cloud Engineering Bootcamp** | Week 4 - Infrastructure as Code
