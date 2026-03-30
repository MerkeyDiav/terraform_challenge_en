variables {
    server_port = 8080
  cluster_name  = "test-cluster"
  instance_type = "t2.micro"
  min_size      = 1
  max_size      = 2
  environment   = "dev"
  vpc_id        = "vpc-12345678"
  subnet_ids    = ["subnet-12345678", "subnet-87654321"]
  ami_id        = "ami-12345678"
}
run "validate_cluster_name" {
  command = plan

  assert {
    condition     = aws_autoscaling_group.web_asg.name_prefix == "test-cluster-asg"
    error_message = "ASG name prefix must match the cluster_name variable"
  }
}

run "validate_instance_type" {
  command = plan

  assert {
    condition     = aws_launch_template.web_lt.instance_type == "t2.micro"
    error_message = "Instance type must match the instance_type variable"
  }
}

run "validate_security_group_port" {
  command = plan

  assert {
    condition     = can(aws_security_group.http_sg.ingress) && length([for i in aws_security_group.http_sg.ingress : i if try(i.from_port, 0) == 8080]) > 0
    error_message = "Security group must allow traffic on port 8080"
  }
}