data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }
}

resource "aws_instance" "sandbox" {
  ami                         = data.aws_ami.amazon_linux.id
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.sandbox.id
  vpc_security_group_ids      = [aws_security_group.sandbox.id]
  associate_public_ip_address = false

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  credit_specification {
    cpu_credits = "standard"
  }

  root_block_device {
    volume_type           = "gp3"
    volume_size           = 8
    encrypted             = true
    delete_on_termination = true
  }

  volume_tags = {
    Project     = "DSO-TAP"
    Environment = "Sandbox"
    ManagedBy   = "Terraform"
    Lab         = "Terraform-EC2"
    Purpose     = "Competency-Training"
    Temporary   = "true"
  }

  tags = {
    Name = "dso-tap-sandbox-ec2"
  }

  depends_on = [terraform_data.sandbox_guard]
}
