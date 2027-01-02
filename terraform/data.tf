data "aws_ami" "amazon_linux" {
  owners      = ["amazon"]
  most_recent = false

  filter {
    name   = "image-id"
    values = ["ami-0960c2f9139091f16"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }
}