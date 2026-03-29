
data "aws_vpc" "existing" {
	count = var.use_existing_vpc ? 1 : 0
	tags = {
		Name = "existing-vpc"
	}
}

locals {
	is_production     = var.environment == "production"
	instance_type     = local.is_production ? "t2.medium" : "t2.micro"
	min_size          = local.is_production ? 3 : 1
	max_size          = local.is_production ? 10 : 3
	enable_monitoring = local.is_production
	deletion_policy   = local.is_production ? "Retain" : "Delete"
	selected_vpc_id   = var.use_existing_vpc ? data.aws_vpc.existing[0].id : var.vpc_id
  
}


resource "aws_security_group" "http_sg" {
	name_prefix = "allow-http-"
	description = "Allow HTTP inbound traffic"
	vpc_id      = local.selected_vpc_id

	ingress {
		description = "HTTP port anywhere"
		from_port   = var.server_port
		to_port     = var.server_port
		protocol    = "tcp"
		cidr_blocks = ["0.0.0.0/0"]
	}

	egress {
		description = "Allow all outbound traffic"
		from_port   = 0
		to_port     = 0
		protocol    = "-1"
		cidr_blocks = var.egress_cidr
	}
}

resource "aws_launch_template" "web_lt" {
  name_prefix   = "${var.cluster_name}-lt"
  image_id      = var.ami_id
  instance_type = local.instance_type
  vpc_security_group_ids = [aws_security_group.http_sg.id]
  user_data = base64encode(<<-EOF
    #!/bin/bash
    yum update -y
    yum install -y httpd
    systemctl start httpd
    systemctl enable httpd
    echo "Hello  version v2" > /var/www/html/index.html
    EOF
  )
}

resource "aws_autoscaling_group" "web_asg" {
  name_prefix = "${var.cluster_name}-asg"
  launch_template {
    id      = aws_launch_template.web_lt.id
    version = "$Latest"
  }
  min_size            = local.min_size
  max_size            = local.max_size
  desired_capacity    = local.min_size
  vpc_zone_identifier = var.subnet_ids
  target_group_arns   = [aws_lb_target_group.web_tg[0].arn]
  tag {
    key                 = "Name"
    value               = "learn-terraform-asg-webserver"
    propagate_at_launch = true
  }
  lifecycle {
	create_before_destroy = true
  }
  force_delete = true
  instance_refresh {
	strategy = "Rolling"
	preferences {
	  min_healthy_percentage = 50

	}
	triggers = [ "launch_template" ]
  }

}

resource "aws_lb" "web_alb" {
	count = var.enable_alb ? 1 : 0
	name               = "${var.cluster_name}-alb"
	internal           = var.is_internal ? true : false
	load_balancer_type = "application"
	security_groups    = [aws_security_group.http_sg.id]
	subnets            = var.subnet_ids
}

resource "aws_lb_target_group" "web_tg" {
	count       = var.enable_alb ? 1 : 0
	name        = "${var.cluster_name}-tg"
	port        = var.server_port
	protocol    = "HTTP"
	vpc_id      = local.selected_vpc_id
	target_type = "instance"
}

resource "aws_lb_listener" "web_listener" {
	count = var.enable_alb ? 1 : 0
	load_balancer_arn = aws_lb.web_alb[0].arn
	port              = var.server_port
	protocol          = "HTTP"
	default_action {
		type             = "forward"
		target_group_arn = aws_lb_target_group.web_tg[0].arn
	}
	// Les ressources d'alarme CloudWatch et SNS sont maintenant définies dans cloudwatch.tf et seront automatiquement prises en compte lors de l'exécution de Terraform dans ce module. Les validations sur les variables sont également en place pour garantir la robustesse de la configuration.
}
