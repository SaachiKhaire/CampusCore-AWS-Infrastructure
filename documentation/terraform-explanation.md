# CampusCore – AWS Terraform Infrastructure Documentation

## 1. Project Overview

CampusCore is an AWS cloud infrastructure project implemented using Terraform (Infrastructure as Code).

The project demonstrates how to deploy and manage a scalable web application infrastructure with load balancing, automatic scaling, health monitoring, and email notifications.

The application runs on Amazon EC2 instances using Nginx and is exposed through an Application Load Balancer (ALB).

**Current application scope:** This project deploys a basic Nginx welcome page. It does not currently include a production Laravel/PHP application or database tier.

## 2. AWS Region and Provider

- AWS Region: Asia Pacific (Mumbai)
- Region code: `ap-south-1`
- Terraform version requirement: `>= 1.5.0`
- AWS provider: `hashicorp/aws`
- AWS provider version constraint: `~> 6.0`

The AWS provider uses the `aws_region` Terraform variable and applies default tags to identify the project, environment, management tool, and infrastructure task.

## 3. Networking

### VPC

The project uses an existing AWS default VPC.

- VPC ID is configured through the `vpc_id` variable.
- Terraform does not create a new VPC.

### Subnets

The project uses two existing public subnets in separate Availability Zones.

- Subnet IDs are configured through the `subnet_ids` variable.
- The Application Load Balancer and Auto Scaling Group use these subnets.

### Internet Gateway and Route

Terraform manages an Internet Gateway attached to the existing VPC and a default route through the existing route table.

- Route table ID is configured through `route_table_id`.
- Destination CIDR: `0.0.0.0/0`.
- Internet-bound traffic is routed through the Internet Gateway.

## 4. Security Groups

Security groups act as virtual firewalls controlling inbound and outbound traffic.

### ALB Security Group

- Allows public HTTP traffic on port 80.
- Allows outbound traffic.

### EC2 Security Group

- Allows SSH access on port 22 only from the configured public IP using a `/32` CIDR.
- Allows HTTP traffic on port 80 only from the ALB security group.
- Allows outbound traffic.

This configuration ensures that application HTTP traffic reaches EC2 instances through the load balancer rather than directly from the internet.

**Security consideration:** The current ALB uses HTTP. HTTPS with an SSL/TLS certificate is a planned improvement.

## 5. EC2 Launch Template

The Launch Template defines the configuration used when the Auto Scaling Group launches EC2 instances.

Configuration includes:

- Amazon Linux 2023 AMI selected through the `aws_ami.amazon_linux` data source.
- The AMI lookup is pinned to a specific image ID for predictable deployments.
- Instance type: `t3.micro` by default.
- EC2 security group.
- 8 GB encrypted gp3 EBS root volume.
- Detailed EC2 monitoring disabled.
- User data script for application setup.

The Launch Template uses `create_before_destroy` to support safer replacement of the template.

### User Data Script

When a new instance launches, the script:

1. Updates installed packages.
2. Installs Nginx.
3. Enables and starts the Nginx service.
4. Creates a basic CampusCore HTML welcome page.

## 6. Application Load Balancer

The project uses an internet-facing Application Load Balancer.

Configuration:

- Name: `campuscore-alb`
- Type: Application Load Balancer
- Scheme: Internet-facing
- Listener: HTTP port 80
- Security group: CampusCore ALB security group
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

Health checks help identify healthy and unhealthy application instances.

## 8. Auto Scaling Group

The Auto Scaling Group manages EC2 instance capacity.

Configuration:

- Minimum capacity: 1
- Desired capacity default: 1
- Maximum capacity: 4
- Instance type: `t3.micro`
- Health check type: EC2
- Health check grace period: 300 seconds

The group uses the Launch Template and registers its instances with the CampusCore target group.

Terraform ignores changes to `desired_capacity` so that automatic scaling adjustments are not overwritten by subsequent Terraform operations.

The last verified deployed capacity was 1 instance. Actual capacity can change dynamically in response to scaling activity.

## 9. Target Tracking Scaling Policy

The project uses an AWS Auto Scaling target-tracking policy.

Configuration:

- Policy type: `TargetTrackingScaling`
- Metric: `ASGAverageCPUUtilization`
- Target CPU utilization: 50%
- Scale-in enabled: Yes

The CPU target is configured through the `cpu_target_value` Terraform variable.

AWS automatically adjusts the number of EC2 instances based on average CPU utilization, subject to the Auto Scaling Group's minimum and maximum capacity.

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
- Dimension: Auto Scaling Group name

### Unhealthy Target Alarm

- Alarm name: `CampusCore-Unhealthy-Targets`
- Metric: `UnHealthyHostCount`
- Namespace: `AWS/ApplicationELB`
- Threshold: Greater than 0
- Evaluation periods: 2
- Datapoints to alarm: 2
- Period: 60 seconds
- Dimensions: ALB and target group ARN suffixes referenced from Terraform resources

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

### Remote State Management with Amazon S3
CampusCore uses an Amazon S3 remote backend to store Terraform state.

**Backend configuration:**
- S3 bucket: `campuscore-terraform-state-494191147255`
- State key: `campuscore/terraform.tfstate`
- AWS region: `ap-south-1` (Mumbai)
- Encryption: SSE-S3 (AES256)
- Versioning: Enabled
- State locking: Native S3 lockfile (`use_lockfile = true`)
- Public access: Blocked

The existing local Terraform state was migrated to S3 using `terraform init -migrate-state`.

The remote state was verified by listing all 15 managed resources and running `terraform plan`, which reported no infrastructure changes.

The S3 backend protects Terraform state storage and supports state recovery and concurrent-operation locking. It does not provide application disaster recovery or database backups.
### Main Terraform files

| File | Purpose |
|---|---|
| `providers.tf` | Terraform version and AWS provider configuration |
| `variables.tf` | Configurable infrastructure variables |
| `terraform.tfvars` | Local variable values; excluded from Git |
| `networking.tf` | Internet Gateway and default route |
| `security_group.tf` | EC2 security group |
| `alb_security_group.tf` | ALB security group |
| `data.tf` | Pinned Amazon Linux AMI lookup |
| `launch_template.tf` | EC2 launch configuration |
| `autoscaling.tf` | Auto Scaling Group |
| `alb.tf` | Application Load Balancer |
| `alb_listener.tf` | HTTP listener |
| `target_group.tf` | Target group and health checks |
| `scaling_policy.tf` | CPU target-tracking policy |
| `cloudwatch_alarms.tf` | CloudWatch alarms |
| `sns.tf` | SNS topic and email subscription |
| `outputs.tf` | Infrastructure outputs |

### Typical Terraform workflow

```powershell
terraform init
terraform fmt -recursive
terraform validate
terraform plan
terraform apply
```

Always review the execution plan before applying infrastructure changes.

The project currently uses local Terraform state. Configuring a secure remote backend with state locking and versioning is a planned improvement.

## 13. CI/CD and Security Scanning

The project uses GitHub Actions to automate Terraform checks.

### Terraform CI Workflow

The workflow runs on pushes and pull requests targeting the main branch.

It performs:

- Terraform formatting checks.
- Terraform initialization without configuring a backend.
- Terraform configuration validation.

### Checkov Security Workflow

Checkov scans Terraform configuration for potential security misconfigurations.

The workflow uses `--soft-fail`, meaning findings are reported but do not necessarily cause the workflow to fail.

A successful workflow run therefore does not guarantee that the infrastructure has no security findings.

## 14. Testing and Verification

The following infrastructure components have been verified during project testing:

- Terraform formatting and validation.
- Terraform plan reporting no configuration differences.
- Application Load Balancer availability.
- Target group health status.
- HTTP response from the ALB.
- Auto Scaling Group configuration.
- CPU target-tracking policy.
- CloudWatch alarms.
- SNS email notification delivery.
- GitHub Actions Terraform CI workflow.

The application endpoint returned HTTP 200 and displayed the CampusCore welcome page during testing.

## 15. Future Improvements

The following enhancements are planned and are not yet implemented:

- Configure a secure S3 remote Terraform backend with state versioning and locking.
- Configure HTTPS using AWS Certificate Manager and a domain.
- Replace SSH access with AWS Systems Manager Session Manager where practical.
- Improve IAM permissions and instance-role security.
- Perform controlled load testing and verify Auto Scaling behavior.
- Review Checkov findings and remediate applicable security issues.
- Implement a multi-region disaster recovery architecture.
- Add a production application and database tier if required.

## 16. Conclusion

CampusCore demonstrates practical AWS infrastructure provisioning and management using Terraform.

It combines networking, security groups, EC2, Application Load Balancing, Auto Scaling, CloudWatch monitoring, SNS notifications, and GitHub Actions automation.

The project provides a foundation for further learning in AWS cloud engineering, Infrastructure as Code, monitoring, automation, and DevOps practices.