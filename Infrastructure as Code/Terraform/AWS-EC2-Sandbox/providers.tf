terraform {
  required_version = ">= 1.10.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region  = "us-east-1"
  profile = "dso-tap-terraform-profile"
  allowed_account_ids = [var.expected_account_id]

  default_tags {
    tags = {
      Project     = "DSO-TAP"
      Environment = "Sandbox"
      ManagedBy   = "Terraform"
      Lab         = "Terraform-EC2"
      Purpose     = "Competency-Training"
      Temporary   = "true"
    }
  }
}
