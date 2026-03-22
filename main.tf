provider "aws" {
  region = "ca-central-1"
}

terraform {
  backend "s3" {
    bucket = "my-bucketterraform-state"
    key    = "terraform.tfstate"
    region = "ca-central-1"
    encrypt = true 
    dynamodb_table = "terraform-state-locks"
    use_lockfile = true
    
  }
}

resource "aws_security_group" "http_sg" {
    name = "allow-http"
    description = "Allow HTTP inbound traffic"
    vpc_id = "vpc-0df1549ece61ab5f8"

    # ingress {
    #     description = "HTTP port anywhere"
    #     from_port = 80
    #     to_port = 80
    #     protocol = "tcp"
    #     cidr_blocks = ["0.0.0.0/0"]
    # }

    egress {
        description = "Allow all outbound traffic"
        from_port = 0
        to_port = 0
        protocol = "-1"
        cidr_blocks = var.egress_cidr
    }
  
}

resource "aws_security_group_rule" "ingress_ports" {
  for_each = var.allowed_ports
  type = "ingress"
  from_port = each.value
  to_port = each.value
  protocol = "tcp"
  cidr_blocks = ["0.0.0.0/0"]
  security_group_id = aws_security_group.http_sg.id
  description = "Allow inbound traffic on port ${each.value}"
}


data "aws_availability_zones" "available" {
  state = "available"
}

data "aws_subnets" "selected" {
  filter {
    name   = "vpc-id"
    values = ["vpc-0df1549ece61ab5f8"]
  }
}

resource "aws_launch_template" "web_lt" {
  name_prefix   = "${var.cluster_name}-lt"
  image_id      = "ami-09155def8f3f1a9ef"
  instance_type = var.instance_type
  vpc_security_group_ids = [aws_security_group.http_sg.id]
  user_data = base64encode(<<-EOF
              #!/bin/bash
              yum update -y
              yum install -y httpd
              systemctl start httpd
              systemctl enable httpd
              echo "Hello World" > /var/www/html/index.html
              EOF
)

}

resource "aws_autoscaling_group" "web_asg" {
  name_prefix = "${var.cluster_name}-asg"
  launch_template {
    id      = aws_launch_template.web_lt.id
    version = "$Latest"
  }
  min_size = var.min_size
  max_size = var.max_size
  desired_capacity = var.min_size
  vpc_zone_identifier = [
    "subnet-0505daf6405eed833",
    "subnet-05bd355af598d7c0b",
    "subnet-0a0e2829dbe5c4626"
  ]
  target_group_arns = [aws_lb_target_group.web_tg.arn]
  tag {
    key = "Name"
    value = "learn-terraform-asg-webserver"
    propagate_at_launch = true
  }
}


resource "aws_lb" "web_alb" {
  name = "${var.cluster_name}-alb"
  internal = false
  load_balancer_type = "application"
  security_groups = [aws_security_group.http_sg.id]
  subnets = data.aws_subnets.selected.ids
}


resource "aws_lb_target_group" "web_tg" {
  name = "${var.cluster_name}-tg"
  port = 80
  protocol = "HTTP"
  vpc_id = "vpc-0df1549ece61ab5f8"
  target_type = "instance"
}

resource "aws_lb_listener" "web_listener" {
  load_balancer_arn = aws_lb.web_alb.arn
  port = 80
  protocol = "HTTP"
  default_action {
    type = "forward"
    target_group_arn = aws_lb_target_group.web_tg.arn
  }
}


resource "aws_s3_bucket" "tf_state" {
  bucket = "my-bucketterraform-state-${terraform.workspace}"
  lifecycle {
    prevent_destroy = false
  }
  
}


resource "aws_s3_bucket_versioning" "enable" {
  bucket = aws_s3_bucket.tf_state.id
  versioning_configuration {
    status = "Enabled"
  }
}


resource "aws_s3_bucket_server_side_encryption_configuration" "default" {
  bucket = aws_s3_bucket.tf_state.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}


resource "aws_dynamodb_table" "terraform_locks" {
  name = "terraform-state-locks"
  billing_mode = "PAY_PER_REQUEST"
  hash_key = "LockID"
  attribute {
    name = "LockID"
    type = "S"
  }
}
