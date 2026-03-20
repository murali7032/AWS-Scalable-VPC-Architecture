# -----------------------
# Networking: VPC, subnets, IGW
# -----------------------
resource "aws_vpc" "main" {
  cidr_block = var.vpc_cidr
  tags       = { Name = "terraform-vpc" }
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id
  tags   = { Name = "terraform-igw" }
}

# public subnets (2 AZs)
resource "aws_subnet" "public" {
  for_each                = toset(var.public_subnet_cidrs)
  vpc_id                  = aws_vpc.main.id
  cidr_block              = each.value
  availability_zone       = element(var.availability_zones, index(var.public_subnet_cidrs, each.value))
  map_public_ip_on_launch = true
  tags                    = { Name = "terraform-public-${each.key}" }
}

# private subnets (2 AZs)
resource "aws_subnet" "private" {
  for_each                = toset(var.private_subnet_cidrs)
  vpc_id                  = aws_vpc.main.id
  cidr_block              = each.value
  availability_zone       = element(var.availability_zones, index(var.private_subnet_cidrs, each.value))
  map_public_ip_on_launch = false
  tags                    = { Name = "terraform-private-${each.key}" }
}

# Route tables
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
  tags = { Name = "terraform-public-rt" }
}

resource "aws_route_table_association" "public_assoc" {
  for_each       = aws_subnet.public
  subnet_id      = each.value.id
  route_table_id = aws_route_table.public.id
}

# NAT Gateway in Public Subnet (az2) for private subnet outbound internet
resource "aws_eip" "nat" {
  domain     = "vpc"
  tags       = { Name = "terraform-nat-eip" }
  depends_on = [aws_internet_gateway.igw]
  lifecycle {
    create_before_destroy = true
    ignore_changes        = [domain]
  }
}

resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.nat.id
  subnet_id     = values(aws_subnet.public)[1].id
  tags          = { Name = "terraform-nat" }
  depends_on    = [aws_internet_gateway.igw]
  lifecycle {
    create_before_destroy = true
    ignore_changes        = [allocation_id, subnet_id]
  }
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat.id
  }
  route {
    cidr_block         = "192.168.0.0/16"
    transit_gateway_id = aws_ec2_transit_gateway.transit_gateway.id
  }
  tags = { Name = "terraform-private-rt" }
}

resource "aws_route_table_association" "private_assoc" {
  for_each       = aws_subnet.private
  subnet_id      = each.value.id
  route_table_id = aws_route_table.private.id
}
