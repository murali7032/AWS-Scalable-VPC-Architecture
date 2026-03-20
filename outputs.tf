output "vpc_id" {
  value = aws_vpc.main.id
}

output "public_subnets" {
  value = [for s in aws_subnet.public : s.id]
}

output "private_subnets" {
  value = [for s in aws_subnet.private : s.id]
}

output "nat_gateway_id" {
  value = aws_nat_gateway.nat.id
}

output "nat_gateway_public_ip" {
  value = aws_eip.nat.public_ip
}

output "nat_gateway_private_ip" {
  value = aws_nat_gateway.nat.private_ip
}

output "asg_id" {
  value = aws_autoscaling_group.asg.id
}

output "asg_name" {
  value = aws_autoscaling_group.asg.name
}

########################################################

output "alb_dns" {
  value = aws_lb.alb.dns_name
}

########################################################

output "bastion_public_ip" {
  value = aws_instance.bastion.public_ip
}
