# Root module: infrastructure is split across:
#   providers.tf       - Terraform & AWS provider
#   vpc.tf             - Main VPC, subnets, IGW, NAT, route tables
#   transit_gateway.tf - Transit Gateway and VPC attachments
#   asg.tf             - Auto Scaling Group, launch template, target group
#   alb.tf             - Application Load Balancer and listener
#   bastion.tf         - Bastion VPC and bastion host
#   variables.tf       - Input variables
#   outputs.tf         - Output values
