variable "server_port" {
  description = "The port on which the server will listen"
  type        = number
  default     = 80
}

variable "instance_type" {
  description = "The type of EC2 instance to create"
  type        = string
  default     = "t2.micro"
  validation {
    condition     = can(regex("^t[23]\\.", var.instance_type))
    error_message = "Instance type must be a t2 or t3 family type."
  }
}

variable "egress_cidr" {
  description = "CIDR block for outbound traffic"
  type = list(string)
  default = [ "0.0.0.0/0" ]
}

variable "cluster_name" {
  description = "Name to use for the cluster"
  type        = string          
  default = "terraform-asg-webserver"
}
variable "min_size" {
  description = "Min instances number in ASG"
  type = number
  default = 2
}

variable "max_size" {
  description = "Max instances number in ASG"
  type = number
  default = 5
}

variable "vpc_id" {
  description = "ID of the VPC to deploy resources into"
  type        = string
}

variable "subnet_ids" {
  description = "List of subnet IDs for ASG and ALB"
  type        = list(string)
}

variable "ami_id" {
  description = "AMI ID to use for EC2 instances"
  type        = string
  sensitive = true
}

variable "is_internal" {
  description = "conditional use of public or private alb"
  type = bool
  default = false
}

variable "enable_alb" {
  description = "active or not loadbalancer creation"
  type = bool
  default = true
}


variable "environment" {
  description = "deployment environment dev or prod"
  type = string

  validation {
    condition = contains(["dev", "prod"], var.environment)
    error_message = "Environment must be either 'dev' or 'prod'."
  }
}

variable "use_existing_vpc" {
  description = "Whether to use an existing VPC or create a new one"
  type        = bool
  default     = false
  
}
