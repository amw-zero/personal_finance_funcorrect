variable "aws_region" {
  description = "AWS region in which to create the instance."
  type        = string
  default     = "us-east-1"
}

variable "allowed_cidr" {
  description = "Your public IPv4 address or network in CIDR notation, for example 203.0.113.10/32."
  type        = string

  validation {
    condition     = can(cidrnetmask(var.allowed_cidr)) && var.allowed_cidr != "0.0.0.0/0"
    error_message = "Provide a valid, restricted IPv4 CIDR; 0.0.0.0/0 is not allowed."
  }
}

variable "instance_type" {
  description = "x86_64 EC2 instance type; building the React app and Rails image requires memory."
  type        = string
  default     = "t3.medium"
}

variable "repository_url" {
  description = "Public Git repository containing the application and Dockerfile."
  type        = string
  default     = "https://github.com/amw-zero/personal_finance_funcorrect.git"
}

variable "repository_ref" {
  description = "Branch, tag, or commit to deploy; it must include the deployment files."
  type        = string
  default     = "main"
}
