provider "aws" {
  region = "us-east-1"
}


resource "aws_instance" "ec2-test" {
  ami = "ami-0b6c6ebed2801a5cb"
  instance_type = "t2.micro"
  security_groups = [aws_security_group.http_sg.name]
  user_data = <<-EOF
              #!/bin/bash
              yum update -y
              yum install -y httpd
              systemctl start httpd
              systemctl enable httpd
              echo "Hello, World!" > /var/www/html/index.html
              EOF

  tags = {
    Name = "learn-terraform e"
  }

}

resource "aws_security_group" "http_sg" {
    name = "allow-http"
    description = "Allow HTTP inbound traffic"
    vpc_id = "vpc-0887c42cb29f52140"

    ingress {
        description = "HTTP port anywhere"
        from_port = 80
        to_port = 80
        protocol = "tcp"
        cidr_blocks = ["172.31.0.0/16"]
    }

    egress {
        description = "Allow all outbound traffic"
        from_port = 0
        to_port = 0
        protocol = "-1"
        cidr_blocks = ["172.31.0.0/16"]
    }
  
}

output "instance_id" {
  value = aws_instance.ec2-test.id
}
