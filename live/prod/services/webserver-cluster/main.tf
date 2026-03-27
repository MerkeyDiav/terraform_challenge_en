module "webserver_cluster" {
  source = "github.com/MerkeyDiav/terraform-aws-webserver-cluster?ref=v0.0.2"
  # Only include variables that are defined in the module's input variables.
  # For example, if the module expects "cluster_name" and "instance_type", keep them.
  # Remove the rest or check the module's documentation for valid inputs.
}

output "alb_dns_name" {
  value = module.webserver_cluster.alb_dns_name
}
