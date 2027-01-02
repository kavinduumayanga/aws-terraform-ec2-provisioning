variable "aws_region" {
  description = "AWS region where resources will be provisioned"
  type        = string
  default     = "us-east-1"
}

variable "aws_profile" {
  description = "AWS CLI named profile used for authentication"
  type        = string
  default     = "terraops"
}

variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "TerraOps"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "instance_name" {
  description = "Name of the EC2 instance"
  type        = string
  default     = "terraops-web"
}

variable "security_group_name" {
  description = "Name of the EC2 security group"
  type        = string
  default     = "terraops-web-sg"
}

variable "ssh_cidr" {
  description = "Public IPv4 address allowed to access EC2 via SSH"
  type        = string

  validation {
    condition     = can(cidrnetmask(var.ssh_cidr)) && endswith(var.ssh_cidr, "/32")
    error_message = "Set ssh_cidr to a single IPv4 address with a /32 prefix."
  }
}
