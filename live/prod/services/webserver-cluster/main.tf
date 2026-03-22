module "webserver_cluster" {
  source        = "github.com/MerkeyDiav/terraform-aws-webserver-cluster?ref=v0.0.2"
  cluster_name  = "webservers-prod"
  instance_type = "t2.medium"
  min_size      = 3
  max_size      = 6
  server_port   = 80
  egress_cidr   = ["0.0.0.0/0"]
  vpc_id        = "vpc-0df1549ece61ab5f8"
  subnet_ids    = [
    "subnet-0505daf6405eed833",
    "subnet-05bd355af598d7c0b",
    "subnet-0a0e2829dbe5c4626"
  ]
  ami_id        = "ami-09155def8f3f1a9ef"
}

output "alb_dns_name" {
  value = module.webserver_cluster.alb_dns_name
}
