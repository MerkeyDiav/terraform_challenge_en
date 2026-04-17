variable "app_name" {
  description = "Application name"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}

# Primary region variables
variable "primary_ami_id" {
  description = "AMI ID for primary region EC2 instances"
  type        = string
}

variable "primary_vpc_cidr" {
  description = "VPC CIDR for primary region"
  type        = string
}

variable "primary_public_subnet_cidrs" {
  description = "List of public subnet CIDRs for primary region"
  type        = list(string)
}

variable "primary_private_subnet_cidrs" {
  description = "List of private subnet CIDRs for primary region"
  type        = list(string)
}

variable "primary_availability_zones" {
  description = "List of availability zones for primary region"
  type        = list(string)
}

# Secondary region variables
variable "secondary_ami_id" {
  description = "AMI ID for secondary region EC2 instances"
  type        = string
}

variable "secondary_vpc_cidr" {
  description = "VPC CIDR for secondary region"
  type        = string
}

variable "secondary_public_subnet_cidrs" {
  description = "List of public subnet CIDRs for secondary region"
  type        = list(string)
}

variable "secondary_private_subnet_cidrs" {
  description = "List of private subnet CIDRs for secondary region"
  type        = list(string)
}

variable "secondary_availability_zones" {
  description = "List of availability zones for secondary region"
  type        = list(string)
}

# EC2 variables
variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}

variable "min_size" {
  description = "Minimum number of EC2 instances"
  type        = number
}

variable "max_size" {
  description = "Maximum number of EC2 instances"
  type        = number
}

variable "desired_capacity" {
  description = "Desired number of EC2 instances"
  type        = number
}

# RDS variables
variable "db_name" {
  description = "Database name"
  type        = string
}

variable "db_username" {
  description = "Database username"
  type        = string
  sensitive   = true
}

variable "db_password" {
  description = "Database password"
  type        = string
  sensitive   = true
}

# Route53 variables
variable "hosted_zone_id" {
  description = "Route53 hosted zone ID"
  type        = string
}

variable "domain_name" {
  description = "Domain name for the application"
  type        = string
}
