terraform {
  required_version = "~> 1.8.5"

  required_providers {
    aws = {
      version = "~> 5.82.2"
      source  = "hashicorp/aws"
    }
  }
}

# ---------------------------------------------------------------
# Provider
# ---------------------------------------------------------------
provider "aws" {
  region = var.aws_region
}

# ---------------------------------------------------------------
# Variables
# ---------------------------------------------------------------
variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "us-east-1"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro"
}

variable "key_name" {
  description = "Name of an existing EC2 Key Pair for SSH access"
  type        = string
  default     = ""
}

variable "ami_id" {
  description = "AMI ID to use for the instance (default: Amazon Linux 2023 in us-east-1)"
  type        = string
  default     = "ami-0c02fb55956c7d316" # Amazon Linux 2023 - us-east-1
}

# ---------------------------------------------------------------
# Security Group — allow SSH + HTTP inbound, all outbound
# ---------------------------------------------------------------
resource "aws_security_group" "ec2_sg" {
  name        = "ec2-demo-sg"
  description = "Allow SSH and HTTP inbound traffic"

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Restrict to your IP in production
  }

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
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
    Name = "ec2-demo-sg"
  }
}

# ---------------------------------------------------------------
# EC2 Instance
# ---------------------------------------------------------------
resource "aws_instance" "demo_ec2" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  key_name               = var.key_name != "" ? var.key_name : null
  vpc_security_group_ids = [aws_security_group.ec2_sg.id]

  # Install and start nginx on first boot
  user_data = <<-EOF
    #!/bin/bash
    yum update -y
    yum install -y nginx
    systemctl enable nginx
    systemctl start nginx
  EOF

  tags = {
    Name        = "demo-ec2-instance"
    Environment = "dev"
  }
}

# ---------------------------------------------------------------
# Outputs
# ---------------------------------------------------------------
output "instance_id" {
  description = "EC2 Instance ID"
  value       = aws_instance.demo_ec2.id
}

output "public_ip" {
  description = "Public IP of the EC2 instance"
  value       = aws_instance.demo_ec2.public_ip
}

output "public_dns" {
  description = "Public DNS of the EC2 instance"
  value       = aws_instance.demo_ec2.public_dns
}
