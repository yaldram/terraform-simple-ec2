variable "aws_region" {
  type        = string
  description = "AWS region to deploy into"
  default     = "ap-south-1"
}

variable "project_name" {
  type        = string
  description = "Prefix for resource names"
  default     = "simple-ec2"
}

variable "environment" {
  type        = string
  description = "Deployment Environment"
  default     = "dev"
}

variable "allowed_ports" {
  type        = list(number)
  description = "List of ports allowed from anywhere (HTTP/HTTPS)"
  default     = [80, 443]
}

variable "admin_cidr" {
  type        = string
  description = "CIDR block allowed for SSH access (your IP)"
}
