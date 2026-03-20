# Bastion VPC (192.168.0.0/16) and bastion host for SSH access
resource "aws_vpc" "bastion" {
  cidr_block = "192.168.0.0/16"
  tags = {
    Name = "terraform-bastion-vpc"
  }
}

resource "aws_subnet" "bastion" {
  vpc_id            = aws_vpc.bastion.id
  cidr_block        = "192.168.0.0/24"
  availability_zone = "ap-south-2a"
  tags = {
    Name = "terraform-bastion-subnet"
  }
}

resource "aws_internet_gateway" "bastion" {
  vpc_id = aws_vpc.bastion.id
  tags = {
    Name = "terraform-bastion-igw"
  }
}

resource "aws_route_table" "bastion" {
  vpc_id = aws_vpc.bastion.id
  route {
    cidr_block     = "0.0.0.0/0"
    gateway_id     = aws_internet_gateway.bastion.id
  }
  route {
    cidr_block         = var.vpc_cidr
    transit_gateway_id = aws_ec2_transit_gateway.transit_gateway.id
  }
  tags = {
    Name = "terraform-bastion-rt"
  }
}

resource "aws_route_table_association" "bastion" {
  subnet_id      = aws_subnet.bastion.id
  route_table_id = aws_route_table.bastion.id
}

resource "aws_security_group" "bastion" {
  name        = "terraform-bastion-security-group"
  description = "Allow SSH traffic"
  vpc_id      = aws_vpc.bastion.id
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name = "terraform-bastion-security-group"
  }
}

resource "aws_instance" "bastion" {
  ami                         = var.ami_id
  instance_type               = var.bastion_instance_type
  subnet_id                   = aws_subnet.bastion.id
  vpc_security_group_ids      = [aws_security_group.bastion.id]
  key_name                    = var.key_pair_name != "" ? var.key_pair_name : null
  associate_public_ip_address = true
  tags = {
    Name = "terraform-bastion-host"
  }
}
