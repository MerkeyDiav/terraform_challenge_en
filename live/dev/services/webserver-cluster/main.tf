terraform {
  cloud {
    organization = "devops-acme"

    workspaces {
      name = "webserver-cluster-dev"
    }
  }
}
module "webserver_cluster" {
  source = "../../../../modules/services/webserver-cluster"
  use_existing_vpc = false
  environment = "dev"
  cluster_name  = "webservers-dev"
  instance_type = "t2.micro"
  min_size      = 2
  max_size      = 4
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



# Appel du module multi-region avec le bon chemin relatif et les providers aliasés
module "multi_region_app" {
  source   = "../../../../modules/multi_region"
  app_name = "my-app"

  providers = {
    aws.primary = aws.primary
    aws.replica = aws.replica
  }
}