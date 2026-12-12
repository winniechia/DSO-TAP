output "vpc_id" {
  description = "Sandbox VPC ID"
  value       = aws_vpc.sandbox.id
}

output "subnet_id" {
  description = "Sandbox private subnet ID"
  value       = aws_subnet.sandbox.id
}

output "security_group_id" {
  description = "Sandbox security group ID"
  value       = aws_security_group.sandbox.id
}

output "instance_id" {
  description = "Sandbox EC2 instance ID"
  value       = aws_instance.sandbox.id
}

output "instance_state" {
  description = "EC2 instance state"
  value       = aws_instance.sandbox.instance_state
}

output "private_ip" {
  description = "EC2 private IP address"
  value       = aws_instance.sandbox.private_ip
}

output "public_ip" {
  description = "Expected to be empty"
  value       = aws_instance.sandbox.public_ip
}

output "root_volume_id" {
  description = "Encrypted root EBS volume ID"
  value       = aws_instance.sandbox.root_block_device[0].volume_id
}
