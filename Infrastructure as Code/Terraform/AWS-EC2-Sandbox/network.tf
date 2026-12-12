resource "aws_vpc" "sandbox" {
  cidr_block           = "10.100.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = false

  tags = {
    Name = "dso-tap-sandbox-vpc"
  }

  depends_on = [terraform_data.sandbox_guard]
}

resource "aws_subnet" "sandbox" {
  vpc_id                  = aws_vpc.sandbox.id
  cidr_block              = "10.100.1.0/24"
  map_public_ip_on_launch = false

  tags = {
    Name = "dso-tap-sandbox-subnet"
  }
}

resource "aws_security_group" "sandbox" {
  name        = "dso-tap-sandbox-sg"
  description = "Isolated EC2 sandbox with no network access"
  vpc_id      = aws_vpc.sandbox.id

  ingress = []
  egress  = []

  tags = {
    Name = "dso-tap-sandbox-sg"
  }
}
