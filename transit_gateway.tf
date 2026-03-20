# Transit Gateway and VPC attachments for private communication between main and bastion VPCs
resource "aws_ec2_transit_gateway" "transit_gateway" {
  description = "Transit Gateway for private communication"
  tags = {
    Name = "terraform-transit-gateway"
  }
}

resource "aws_ec2_transit_gateway_vpc_attachment" "main" {
  transit_gateway_id = aws_ec2_transit_gateway.transit_gateway.id
  vpc_id             = aws_vpc.main.id
  subnet_ids         = [values(aws_subnet.private)[0].id, values(aws_subnet.private)[1].id]
  tags = {
    Name = "terraform-transit-gateway-vpc-attachment"
  }
}

resource "aws_ec2_transit_gateway_vpc_attachment" "bastion" {
  transit_gateway_id = aws_ec2_transit_gateway.transit_gateway.id
  vpc_id             = aws_vpc.bastion.id
  subnet_ids         = [aws_subnet.bastion.id]
  tags = {
    Name = "terraform-transit-gateway-bastion-vpc-attachment"
  }
}
