variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "eu-north-1"
}

variable "project_name" {
  description = "Project name used for resource naming"
  type        = string
  default     = "iam-security-demo"
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "owner" {
  description = "Owner of the resources (your name or team)"
  type        = string
  default     = "security-team"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"

  validation {
    condition     = can(regex("^t[23]\\.(nano|micro|small|medium)$", var.instance_type))
    error_message = "Instance type must be a cost-effective T2 or T3 instance."
  }
}

variable "admin_ip_cidr" {
  description = "CIDR block for SSH access (e.g., your public IP/32)"
  type        = string

  validation {
    condition     = can(cidrhost(var.admin_ip_cidr, 0))
    error_message = "Must be a valid CIDR block (e.g., 203.0.113.45/32)."
  }
}

variable "enable_ssh" {
  description = "Enable SSH access (set to false for production, use SSM instead)"
  type        = bool
  default     = true
}
