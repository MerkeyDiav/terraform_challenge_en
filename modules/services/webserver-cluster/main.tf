
resource "aws_security_group" "http_sg" {
	name        = "allow-http"
	description = "Allow HTTP inbound traffic"
	vpc_id      = var.vpc_id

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
	min_size            = var.min_size
	max_size            = var.max_size
	desired_capacity    = var.min_size
	vpc_zone_identifier = var.subnet_ids
	target_group_arns   = [aws_lb_target_group.web_tg.arn]
	tag {
		key                 = "Name"
		value               = "learn-terraform-asg-webserver"
		propagate_at_launch = true
	}
}

resource "aws_lb" "web_alb" {
	name               = "${var.cluster_name}-alb"
	internal           = false
	load_balancer_type = "application"
	security_groups    = [aws_security_group.http_sg.id]
	subnets            = var.subnet_ids
}

resource "aws_lb_target_group" "web_tg" {
	name        = "${var.cluster_name}-tg"
	port        = var.server_port
	protocol    = "HTTP"
	vpc_id      = var.vpc_id
	target_type = "instance"
}

resource "aws_lb_listener" "web_listener" {
	load_balancer_arn = aws_lb.web_alb.arn
	port              = var.server_port
	protocol          = "HTTP"
	default_action {
		type             = "forward"
		target_group_arn = aws_lb_target_group.web_tg.arn
	}
}
