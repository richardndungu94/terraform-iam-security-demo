# Security Group for EC2 Instance
resource "aws_security_group" "app_server" {
  name        = "${var.project_name}-app-server-sg"
  description = "Security group for application server - restrictive access"

  tags = {
    Name = "App Server Security Group"
  }
}

# SSH access - ONLY from your IP (not 0.0.0.0/0!)
resource "aws_security_group_rule" "ssh_ingress" {
  count = var.enable_ssh ? 1 : 0

  type              = "ingress"
  from_port         = 22
  to_port           = 22
  protocol          = "tcp"
  cidr_blocks       = [var.admin_ip_cidr]
  description       = "SSH access from admin IP only"
  security_group_id = aws_security_group.app_server.id
}

# HTTPS egress - Allow instance to download packages securely
resource "aws_security_group_rule" "https_egress" {
  type              = "egress"
  from_port         = 443
  to_port           = 443
  protocol          = "tcp"
  cidr_blocks       = ["0.0.0.0/0"]
  description       = "HTTPS outbound for package downloads"
  security_group_id = aws_security_group.app_server.id
}

# HTTP egress - Only for AWS services that don't support HTTPS
resource "aws_security_group_rule" "http_egress" {
  type              = "egress"
  from_port         = 80
  to_port           = 80
  protocol          = "tcp"
  cidr_blocks       = ["0.0.0.0/0"]
  description       = "HTTP outbound for AWS services"
  security_group_id = aws_security_group.app_server.id
}

# S3 endpoint access (VPC endpoint would be better for production)
# This allows the instance to reach S3 service
resource "aws_security_group_rule" "s3_egress" {
  type              = "egress"
  from_port         = 443
  to_port           = 443
  protocol          = "tcp"
  prefix_list_ids   = [data.aws_prefix_list.s3.id]
  description       = "S3 service access via HTTPS"
  security_group_id = aws_security_group.app_server.id
}

# Get S3 prefix list for the region
data "aws_prefix_list" "s3" {
  filter {
    name   = "prefix-list-name"
    values = ["com.amazonaws.${var.aws_region}.s3"]
  }
}
