terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.50.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  # Default tags automatically applied to every provisioned cloud resource
  default_tags {
    tags = {
      Project     = "p4-aws-ai-platform"
      Environment = var.environment
      ManagedBy   = "Terraform"
      Owner       = "Uma"
    }
  }
}
