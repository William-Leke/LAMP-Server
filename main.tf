# Configure the AWS Provider
provider "aws" {
  region = "us-east-2"  
}

# Fetch available availability zones in the region
data "aws_availability_zones" "available" {
  state = "available"
}
# Fetch the latest Amazon Linux 2 AMI forr the EC2 instance
data "aws_ami" "amazon_linux_2" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# Create a VPC for the LAMP stack
resource "aws_vpc" "lamp" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "lamp-vpc"
  }
}

# Create an Internet Gateway 
resource "aws_internet_gateway" "lamp" {
  vpc_id = aws_vpc.lamp.id

  tags = {
    Name = "lamp-igw"
  }
}

# Create a Public Subnet
resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.lamp.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true
  availability_zone       = data.aws_availability_zones.available.names[0]

  tags = {
    Name = "lamp-public-subnet"
  }
}

# Create a Route Table
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.lamp.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.lamp.id
  }

  tags = {
    Name = "lamp-public-rt"
  }
}

# Associate Route Table with Public Subnet
resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

# Create a Security Group
resource "aws_security_group" "lamp" {
  name        = "lamp-sg"
  description = "Allow HTTP and SSH"
  vpc_id      = aws_vpc.lamp.id

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "SSH"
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
    Name = "lamp-sg"
  }
}

# Launch an EC2 Instance
resource "aws_instance" "lamp" {
  ami                    = data.aws_ami.amazon_linux_2.id
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.lamp.id]

  user_data = <<-EOF
              #!/bin/bash
              yum update -y
              yum install -y httpd mariadb-server php php-mysqlnd
              systemctl enable httpd
              systemctl start httpd
              systemctl enable mariadb
              systemctl start mariadb
              echo "<?php phpinfo(); ?>" > /var/www/html/index.php
              EOF

  tags = {
    Name = "lamp-instance"
  }
}

# Output the Public IP and DNS of the EC2 Instance
output "lamp_public_ip" {
  value = aws_instance.lamp.public_ip
}

output "lamp_public_dns" {
  value = aws_instance.lamp.public_dns
}

