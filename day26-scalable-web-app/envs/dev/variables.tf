variable "environment" {
	description = "Deployment environment (dev, staging, production)"
	type        = string
}

variable "ami_id" {
	description = "AMI ID for EC2 instances"
	type        = string
}

variable "app_name" {
	description = "Name prefix for the ALB and related resources"
	type        = string
}

variable "vpc_id" {
	description = "VPC ID where resources will be created"
	type        = string
}

variable "public_subnet_ids" {
	description = "List of public subnet IDs for the ALB"
	type        = list(string)
}

variable "private_subnet_ids" {
	description = "List of private subnet IDs for the ASG"
	type        = list(string)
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
	description = "Desired number of instances at launch"
	type        = number
}
