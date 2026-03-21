# webserver-cluster Terraform Module

This module creates a reusable web server cluster (ALB, ASG, Security Group, Launch Template, etc.).

## Usage Example

module "webserver_cluster" {
  source        = "../../../../modules/services/webserver-cluster"
  cluster_name  = "webservers-dev"
  instance_type = "t2.micro"
  min_size      = 2
  max_size      = 4
  # ...
}
