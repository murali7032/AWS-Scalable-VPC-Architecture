# Auto Scaling Group (Min: 2, Max: 4) in private subnets across AZs
resource "aws_security_group" "asg" {
  name        = "terraform-asg-security-group"
  description = "Security group for ASG instances in private subnets"
  vpc_id      = aws_vpc.main.id

  # Allow HTTP from ALB
  ingress {
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }
  # Allow SSH from Bastion Host (bastion VPC via Transit Gateway)
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["192.168.0.0/16"]
    description = "Allow SSH from bastion VPC"
  }
  # Allow ICMP (ping) from Bastion Host
  ingress {
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = ["192.168.0.0/16"]
    description = "Allow ping from bastion VPC"
  }
  # Allow ICMP (ping) from within the main VPC
  ingress {
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = [var.vpc_cidr]
    description = "Allow ping from within main VPC"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "terraform-asg-security-group"
  }
}

resource "aws_launch_template" "foobar" {
  name_prefix            = "terraform-launch-template"
  image_id               = var.ami_id
  instance_type          = var.instance_type
  vpc_security_group_ids = [aws_security_group.asg.id]
  key_name               = var.key_pair_name != "" ? var.key_pair_name : null
  iam_instance_profile {
    name = aws_iam_instance_profile.s3_cw_profile.name
  }

  user_data = base64encode(<<EOF
  #!/bin/bash
  sudo apt-get update -y
  sudo apt-get install -y amazon-cloudwatch-agent
  sudo systemctl start amazon-cloudwatch-agent.service
  sudo systemctl enable amazon-cloudwatch-agent.service
  /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
  -a fetch-config \
  -m ec2 \
  -c ssm:cloudwatch-agent-config \
  -s
  EOF
  )
}

resource "aws_autoscaling_group" "asg" {
  name                = "terraform-asg"
  desired_capacity    = 2
  min_size            = 2
  max_size            = 4
  vpc_zone_identifier = [values(aws_subnet.private)[0].id, values(aws_subnet.private)[1].id]
  target_group_arns   = [aws_lb_target_group.asg.arn]
  launch_template {
    id      = aws_launch_template.foobar.id
    version = "$Latest"
  }
}

# Target group for ASG (used by ALB)
resource "aws_lb_target_group" "asg" {
  name        = "terraform-asg-target-group"
  port        = 80
  protocol    = "HTTP"
  vpc_id      = aws_vpc.main.id
  target_type = "instance"
  tags = {
    Name = "terraform-asg-target-group"
  }
}
