# Main VPC
resource "aws_vpc" "vpc" {
  cidr_block           = var.vpc_cidr                # IP address range
  enable_dns_hostnames = var.enable_vpc_dns_hostname # Assigns public DNS hostnames to instances with public IPs
  enable_dns_support   = var.enable_vpc_dns_support  # Enables DNS resolution using the VPC's DNS resolver

  # Adds metadata tags to the VPC
  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-vpc"
  })
}

# Private subnet for the VPC
resource "aws_subnet" "private_subnet" {
  vpc_id                  = aws_vpc.vpc.id                          # Connects the subnet to the VPC
  cidr_block              = var.private_subnet_cidr                 # Sets the subnet's IP address range
  availability_zone       = var.private_subnet_az                   # Specifies the AZ for the subnet
  map_public_ip_on_launch = var.public_ip_assignment_private_subnet # Not assigning public IPs to launched instances

  # Adds metadata tags to the private subnet
  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-vpc-private-subnet"
  })
}

# Public subnet for the VPC
resource "aws_subnet" "public_subnet" {
  vpc_id                  = aws_vpc.vpc.id                         # Connects the subnet to the VPC
  cidr_block              = var.public_subnet_cidr                 # Sets the subnet's IP address range
  availability_zone       = var.public_subnet_az                   # Specifies the AZ for the subnet
  map_public_ip_on_launch = var.public_ip_assignment_public_subnet # Not assigning public IPs to launched instances, assign in the instance configuration if needed.

  # Adds metadata tags to the public subnet
  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-vpc-public-subnet"
  })
}

# IGW for the VPC
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.vpc.id # Attaches the gateway to the VPC

  # Adds metadata tags to the IGW
  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-igw"
  })
}

# RT for the public subnet
resource "aws_route_table" "public_rtb" {
  vpc_id = aws_vpc.vpc.id # Associates the RT with the VPC

  # Route for outbound internet traffic
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  # Adds metadata tags to the RT
  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-public-route-table"
  })
}

# Associates the public subnet with its RT
resource "aws_route_table_association" "public_rtba" {
  subnet_id      = aws_subnet.public_subnet.id   # Selects the public subnet
  route_table_id = aws_route_table.public_rtb.id # Selects the public RT
}

# Security group for the instance
resource "aws_security_group" "instance" {
  name        = "${local.name_prefix}-instance"         # SG Name
  description = "Outbound access for the test instance" # SG Purpose
  vpc_id      = aws_vpc.vpc.id                          # Attaches the SG to the VPC

  # Allows outbound network traffic
  egress {
    from_port   = 0             # Port range value, ignored for all protocols
    to_port     = 0             # Port range value, ignored for all protocols
    protocol    = "-1"          # Allows all protocols
    cidr_blocks = ["0.0.0.0/0"] # Allows traffic to any IPv4 destination
  }

  # Allows SSH inbound network traffic
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allows HTTP inbound traffic
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allows HTTPS inbound traffic
  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Adds metadata tags to the SG
  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-sg-instance"
  })
}
