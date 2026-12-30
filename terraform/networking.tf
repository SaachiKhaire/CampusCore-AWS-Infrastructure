
# Internet Gateway for existing CampusCore VPC
resource "aws_internet_gateway" "campuscore_igw" {
  vpc_id = var.vpc_id

  tags = {
    Name = "${var.project_name}-igw"
  }
}

# Restore internet access through the existing main route table
resource "aws_route" "campuscore_default_route" {
  route_table_id         = "rtb-00fc0b06de468f1d9"
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.campuscore_igw.id
}
