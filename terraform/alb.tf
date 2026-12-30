
resource "aws_lb" "campuscore_alb" {
  name               = "campuscore-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb_sg.id]

  subnets = var.subnet_ids

  enable_deletion_protection = false

  tags = {
    Name    = "CampusCore-ALB"
    Project = var.project_name
  }
}
