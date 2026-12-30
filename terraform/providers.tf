
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "ap-south-1"

  default_tags {
    tags = {
      Project     = "CampusCore"
      Environment = "Development"
      ManagedBy   = "Terraform"
      Task        = "EC2-Auto-Scaling"
    }
  }
}
