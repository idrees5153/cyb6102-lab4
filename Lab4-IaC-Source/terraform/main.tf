terraform {
  required_version = "= 1.13.5"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "= 6.44.0"
    }
  }
}

provider "aws" {
  region                      = "us-east-1"
  skip_credentials_validation = true
  skip_requesting_account_id  = true
  skip_metadata_api_check     = true
}

variable "use_cmk" {
  type    = bool
  default = false
}

variable "block_public_access" {
  type    = bool
  default = true
}

locals {
  bucket_name = "cyb6102-lab4-policy-test"
}

resource "aws_s3_bucket" "storage" {
  bucket = local.bucket_name
}

resource "aws_s3_bucket_server_side_encryption_configuration" "storage" {
  bucket = local.bucket_name

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = var.use_cmk ? "aws:kms" : "AES256"

      kms_master_key_id = var.use_cmk ? "arn:aws:kms:us-east-1:000000000000:key/11111111-2222-3333-4444-555555555555" : null
    }
  }
}

resource "aws_s3_bucket_public_access_block" "storage" {
  bucket = local.bucket_name

  block_public_acls       = var.block_public_access
  block_public_policy     = var.block_public_access
  ignore_public_acls      = var.block_public_access
  restrict_public_buckets = var.block_public_access
}
