variable "aws_region" {
  type    = string
  default = "ap-south-2"
}

variable "vpc_cidr" {
  type    = string
  default = "172.32.0.0/16"
}

variable "public_subnet_cidrs" {
  type    = list(string)
  default = ["172.32.0.0/24", "172.32.1.0/24"]
}

variable "private_subnet_cidrs" {
  type    = list(string)
  default = ["172.32.10.0/24", "172.32.11.0/24"]
}

variable "availability_zones" {
  type    = list(string)
  default = ["ap-south-2a", "ap-south-2b"]
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "ami_id" {
  type    = string
  default = "ami-02774d409be696d81"
}


###############
variable "bastion_instance_type" {
  type    = string
  default = "t3.micro"
}

variable "asg_desired_capacity" {
  type    = number
  default = 2
}

variable "key_pair_name" {
  type        = string
  description = "Existing EC2 key pair (for bastion and instance SSH). Provide empty string to skip SSH."
  default     = "mkreddy"
}

variable "s3_index_bucket" {
  type    = string
  default = "devopsrealtime-index-bucket-terraform-1234567890"
}

