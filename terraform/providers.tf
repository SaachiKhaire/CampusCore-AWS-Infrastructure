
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
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "CampusCore"
      Environment = "Development"
      ManagedBy   = "Terraform"
      Task        = "EC2-Auto-Scaling"
    }
  }
}
variable "route_table_id" {
  description = "Existing VPC route table ID"
  type        = string
  default     = "rtb-00fc0b06de468f1d9"
}