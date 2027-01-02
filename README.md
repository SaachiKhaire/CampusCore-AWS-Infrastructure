# CampusCore – AWS Cloud Infrastructure

An AWS infrastructure project built using **Terraform** to deploy a scalable, monitored, and highly available web application environment.

## Project Overview

CampusCore demonstrates how to provision and manage AWS infrastructure using Infrastructure as Code (IaC).

The infrastructure uses an Application Load Balancer, EC2 Auto Scaling, CloudWatch monitoring, and SNS email notifications to provide a scalable and observable application environment.

**AWS Region:** Asia Pacific (Mumbai) – `ap-south-1`

## Architecture

The infrastructure follows this request flow:

1. Users access the application through an Application Load Balancer.
2. The ALB forwards HTTP traffic to a Target Group.
3. EC2 instances registered with the Target Group serve application requests.
4. Auto Scaling adjusts EC2 capacity based on average CPU utilization.
5. CloudWatch monitors CPU utilization and unhealthy targets.
6. SNS sends email notifications when configured alarms change state.


## AWS Infrastructure Screenshots

### 1. EC2 Auto Scaling Group
![EC2 Auto Scaling Group](screenshots/01-autoscaling-group.png)

### 2. Application Load Balancer
![Application Load Balancer](screenshots/02-application-load-balancer.png)

### 3. Target Group Health
![Target Group Health](screenshots/03-target-group-health.png)

### 4. CloudWatch Monitoring Alarms
![CloudWatch Alarms](screenshots/04-cloudwatch-alarms.png)

### 5. SNS Email Notifications
![SNS Email Subscription](screenshots/05-sns-email-notification.png)
## AWS Services Used

| Service | Purpose |
|---|---|
| Amazon VPC | Network isolation |
| Subnets | Network segmentation across availability zones |
| Internet Gateway | Internet connectivity |
| EC2 | Application compute |
| Launch Template | EC2 launch configuration |
| Application Load Balancer | Distributes incoming traffic |
| Target Group | Registers application instances |
| Auto Scaling Group | Automatically adjusts EC2 capacity |
| CloudWatch | Infrastructure monitoring and alarms |
| SNS | Email notifications |
| IAM | AWS access management |

## Infrastructure Configuration

### Networking
- VPC CIDR: `172.31.0.0/16`
- AWS Region: `ap-south-1`
- Multiple subnets across availability zones
- Internet Gateway configured

### Load Balancing
- Application Load Balancer: `campuscore-alb`
- Listener: HTTP port 80
- Target Group: `campuscore-tg`

### Auto Scaling
- Auto Scaling Group: `CampusCore-asg`
- Minimum instances: 1
- Desired instances: 1
- Maximum instances: 4
- Scaling policy: Target Tracking
- CPU utilization target: 50%

### Security
- EC2 SSH access restricted to a specific IP address.
- EC2 HTTP access permitted from the ALB security group.
- Application traffic routed through the load balancer.

### Monitoring and Notifications
CloudWatch alarms:
- `CampusCore-High-CPU`: CPU utilization above 70%.
- `CampusCore-Unhealthy-Targets`: Unhealthy target count above 0.

SNS:
- Topic: `CampusCore-alerts`
- Email notifications configured and tested successfully.

## Terraform

Terraform is used to provision and manage the infrastructure.

### Prerequisites
- AWS account
- AWS CLI
- Terraform
- Git

### Deployment

Clone the repository:

```powershell
git clone https://github.com/SaachiKhaire/CampusCore-AWS-Infrastructure.git
cd CampusCore-AWS-Infrastructure/terraform
```

Configure AWS credentials:

```powershell
aws configure
```

Initialize Terraform:

```powershell
terraform init
```

Validate configuration:

```powershell
terraform fmt
terraform validate
```

Review infrastructure changes:

```powershell
terraform plan
```

Deploy after reviewing the plan:

```powershell
terraform apply
```

View deployment outputs:

```powershell
terraform output
```

## Testing and Verification

The following tests were performed against the deployed AWS infrastructure:

| Test | Result |
|---|---|
| Terraform validation | Successful |
| ALB HTTP connectivity | HTTP 200 OK |
| EC2 target health | Healthy |
| Auto Scaling Group health | InService / Healthy |
| CPU target tracking policy | Verified |
| Scale-out activity | Successful |
| Scale-in activity | Successful |
| CloudWatch CPU alarm | OK |
| CloudWatch unhealthy target alarm | OK |
| SNS email notification | Received successfully |

### Auto Scaling Demonstration

AWS recorded:
- Scale-out: desired capacity increased from 0 to 2.
- Scale-in: desired capacity decreased from 2 to 1 after low CPU utilization.

Both recorded activities completed successfully.

## Project Highlights

- Infrastructure as Code using Terraform.
- AWS networking and security group configuration.
- Application Load Balancer integration.
- EC2 Auto Scaling with CPU target tracking.
- CloudWatch alarms and monitoring.
- SNS email alert integration.
- Practical troubleshooting using AWS CLI and PowerShell.

## Future Improvements

- HTTPS using AWS Certificate Manager.
- Route 53 domain integration.
- Terraform remote state using S3 and state locking.
- CI/CD automation using GitHub Actions.
- Additional application and infrastructure monitoring.
- Multi-region disaster recovery.
- Automated security and cost checks.

## Important Note

This repository demonstrates the AWS infrastructure layer. It does not currently include a production Laravel/PHP application, database tier, or implemented multi-region disaster recovery.

## Author

**Saachi Khaire**

Information Technology Graduate | AWS Cloud | Linux | Terraform | DevOps

GitHub: https://github.com/SaachiKhaire

## Architecture

![CampusCore AWS Architecture](image.png)

The infrastructure follows this request flow