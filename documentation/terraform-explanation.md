# CampusCore - Terraform Infrastructure Explanation

## 1. Project Overview

CampusCore is an AWS cloud infrastructure project implemented using Terraform (Infrastructure as Code).

The project demonstrates how to deploy and manage a scalable web application infrastructure with load balancing, automatic scaling, health monitoring, and email notifications.

The application runs on Amazon EC2 instances using Nginx and is exposed through an Application Load Balancer.

## 2. AWS Region and Provider

- AWS Region: Asia Pacific (Mumbai)
- Region Code: `ap-south-1`
- Terraform Version Requirement: `>= 1.5.0`
- AWS Provider: `hashicorp/aws`
- AWS Provider Version: `~> 6.0`

Terraform provider default tags identify the project, environment, management tool, and infrastructure task.

## 3. Networking

### VPC

The project uses an existing AWS default VPC.

- VPC ID is provided through the Terraform variable `vpc_id`.
- Terraform does not create a new VPC.

### Subnets

The project uses two existing public subnets located in separate Availability Zones.

- Subnet IDs are configured through `subnet_ids`.
- The Application Load Balancer and Auto Scaling Group use these subnets.

### Internet Gateway and Route

Terraform manages an Internet Gateway attached to the existing VPC and a default route through the configured route table.

The default route (`0.0.0.0/0`) allows internet-bound traffic through the Internet Gateway.

## 4. Security Groups

Security groups act as virtual firewalls controlling inbound and outbound traffic.

### ALB Security Group

- Allows public HTTP traffic on port 80.
- Allows outbound traffic.

### EC2 Security Group

- Allows SSH access on port 22 only from the configured public IP.
- Allows HTTP traffic on port 80 only from the ALB security group.
- Allows outbound traffic.

This configuration ensures that application HTTP traffic reaches EC2 instances through the load balancer rather than directly from the internet.

## 5. EC2 Launch Template

The Launch Template defines the configuration used when the Auto Scaling Group launches EC2 instances.

Configuration includes:

- Amazon Linux 2023 AMI (configured using a specified AMI ID).
- Instance type: `t3.micro` by default.
- EC2 security group.
- 8 GB encrypted gp3 EBS root volume.
- Detailed EC2 monitoring disabled.
- User data script for application setup.

### User Data Script

When a new instance launches, the script:

1. Updates installed packages.
2. Installs Nginx.
3. Enables and starts the Nginx service.
4. Creates a basic CampusCore HTML welcome page.

The Launch Template uses `create_before_destroy` to support safer replacement of the template.

## 6. Application Load Balancer

The project uses an internet-facing Application Load Balancer.

Configuration:

- Name: `campuscore-alb`
- Type: Application Load Balancer
- Scheme: Internet-facing
- Listener: HTTP port 80
- Security Group: CampusCore ALB security group
- Subnets: Two configured public subnets

The ALB distributes incoming application requests across registered EC2 targets.

## 7. Target Group and Health Checks

The ALB forwards requests to the `campuscore-tg` target group.

Configuration:

- Protocol: HTTP
- Port: 80
- Health check path: `/`
- Expected response: HTTP 200
- Health check interval: 30 seconds
- Timeout: 5 seconds
- Healthy threshold: 2
- Unhealthy threshold: 2

The health checks help the load balancer identify healthy and unhealthy application instances.

## 8. Auto Scaling Group

The Auto Scaling Group manages EC2 instance capacity.

Configuration:

- Minimum capacity: 1
- Desired capacity: 1 (last verified deployed configuration)
- Maximum capacity: 4
- Instance type: `t3.micro`
- Health check type: EC2
- Health check grace period: 300 seconds

The group uses the Launch Template and registers its instances with the CampusCore target group.

Terraform ignores changes to `desired_capacity` so that automatic scaling adjustments are not overwritten by subsequent Terraform operations.

Note: The Terraform variable default for desired capacity is currently 2, while the last verified deployed capacity was 1. These values should be reconciled before changing the infrastructure.

## 9. Target Tracking Scaling Policy

The project uses an AWS Auto Scaling target-tracking policy.

Configuration:

- Policy type: `TargetTrackingScaling`
- Metric: `ASGAverageCPUUtilization`
- Target CPU utilization: 50%
- Scale-in enabled: Yes

AWS automatically adjusts the number of EC2 instances based on average CPU utilization.

This helps accommodate changes in application demand.

## 10. CloudWatch Monitoring

Amazon CloudWatch monitors infrastructure metrics through two custom alarms.

### High CPU Alarm

- Alarm name: `CampusCore-High-CPU`
- Metric: `CPUUtilization`
- Namespace: `AWS/EC2`
- Threshold: Greater than 70%
- Evaluation periods: 2
- Datapoints to alarm: 2
- Period: 300 seconds

### Unhealthy Target Alarm

- Alarm name: `CampusCore-Unhealthy-Targets`
- Metric: `UnHealthyHostCount`
- Namespace: `AWS/ApplicationELB`
- Threshold: Greater than 0
- Evaluation periods: 2
- Datapoints to alarm: 2
- Period: 60 seconds

Both alarms send notifications through the CampusCore SNS topic when triggered and when they return to the OK state.

Missing metric data is configured as `notBreaching`.

## 11. SNS Email Notifications

Amazon Simple Notification Service (SNS) delivers CloudWatch alarm notifications through email.

Configuration:

- SNS topic: `CampusCore-alerts`
- Protocol: Email
- Subscription: Confirmed email endpoint

The SNS topic is connected to both CloudWatch alarms.

This allows infrastructure alerts to reach the subscribed email address.

## 12. Terraform Infrastructure Management

Terraform manages the AWS infrastructure through declarative configuration files.

Main Terraform files include:

- `providers.tf` - AWS provider and Terraform version configuration.
- `variables.tf` - Configurable infrastructure variables.
- `networking.tf` - Internet Gateway and default route.
- `security_group.tf` - EC2 security group.
- `alb_security_group.tf` - ALB security group.
- `launch_template.tf` - EC2 launch configuration.
- `autoscaling.tf` - Auto Scaling Group.
- `alb.tf` - Application Load Balancer.
- `alb_listener.tf` - HTTP listener.
- `target_group.tf` - Target group and health checks.
- `scaling_policy.tf` - CPU target-tracking policy.
- `cloudwatch_alarms.tf` - CloudWatch alarms.
- `sns.tf` - SNS topic and email subscription.
- `outputs.tf` - Infrastructure outputs.
- `data.tf` - Amazon Linux AMI lookup (currently not referenced by the Launch Template).

### Typical Terraform Workflow

```powershell
terraform init
terraform fmt -recursive
terraform validate
terraform plan
terraform apply
```

Always review the execution plan before applying infrastructure changes.

## 13. CI/CD and Security Scanning

The project uses GitHub Actions to automate Terraform checks.

### Terraform CI Workflow

The workflow runs on pushes and pull requests targeting the main branch.

It performs:

- Terraform formatting checks.
- Terraform initialization without a backend.
- Terraform configuration validation.

### Checkov Security Workflow

Checkov scans Terraform configuration for potential security misconfigurations.

The workflow uses `--soft-fail`, meaning findings do