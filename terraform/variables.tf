
variable "project_name" {
  description = "Name of the AWS project"
  type        = string
  default     = "CampusCore"
}

variable "aws_region" {
  description = "AWS deployment region"
  type        = string
  default     = "ap-south-1"
}

variable "vpc_id" {
  description = "Existing default VPC ID"
  type        = string
  default     = "vpc-012b89e2e8ad8a8c1"
}

variable "subnet_ids" {
  description = "Two public subnet IDs in separate Availability Zones"
  type        = list(string)

  default = [
    "subnet-05d733f7b7e41c5f2",
    "subnet-08de7c35a8b43e27f"
  ]
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "min_size" {
  description = "Minimum ASG capacity"
  type        = number
  default     = 1
}

variable "desired_capacity" {
  description = "Desired ASG capacity"
  type        = number
  default     = 1
}

variable "max_size" {
  description = "Maximum ASG capacity"
  type        = number
  default     = 4
}

variable "cpu_target_value" {
  description = "Target average CPU utilization percentage"
  type        = number
  default     = 50
}

variable "my_ip" {
  description = "Public IP allowed to access EC2 using SSH"
  type        = string
}