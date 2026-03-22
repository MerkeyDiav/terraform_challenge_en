variable "server_port" {
  description = "The port on which the server will listen"
  type        = number
  default     = 80
}

variable "instance_type" {
  description = "The type of EC2 instance to create"
  type        = string
  default     = "t2.micro"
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

variable "allowed_ports" {
  description = "list of autorized port"
  type = set(number)
  default = [80, 443]
}