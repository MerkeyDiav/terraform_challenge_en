# Day 3: Deploying Your First Server with Terraform

Now, it's time for some hands-on practice! For Day 3, we're going to dive into our very first lab. We'll start simple to get you comfortable. Ready?

What does Terraform code actually look like? It is written in HCL (HashiCorp Configuration Language) using files with the .tf extension. As mentioned before, this is a declarative language: you describe the desired end-state of your infrastructure, and Terraform takes care of provisioning it for you.

Here is a practical example:

```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.92"
    }
  }
  required_version = ">= 1.2"
}
```

<!-- IMAGE 1: Place here -->

In this lab, we are going to provision an EC2 instance. Start by creating a dedicated folder (I named mine 30daytf-challenge) and open it in your code editor. Inside that folder, create a file named main.tf.

> Pro Tip: If you are using VS Code, I highly recommend installing the official "HashiCorp Terraform" extension. It provides syntax highlighting and autocompletion, which makes writing HCL much easier!

<!-- IMAGE 1: Place here -->

The first step in any Terraform project is configuring the Provider you want to use. A provider is a plugin that enables Terraform to communicate with external services such as AWS, Azure, Google Cloud, or even GitHub.

Think of it as a bridge: it translates your HCL code into API calls that the cloud provider understands. Without a provider, Terraform cannot deploy anything; it would be like an engine without fuel. In our case, we will define the AWS provider and set the region to us-east-1 in our main.tf file:

```hcl
# Configure the AWS Provider
provider "aws" {
  region = "us-east-1"
}
```

Terraform uses resource blocks to manage infrastructure, such as virtual networks, compute instances, or higher-level components such as DNS record. The syntax for creating a resource is:

```hcl
# Template
<BLOCK TYPE> "<BLOCK LABEL>" "<BLOCK LABEL>" {
  # Block body
  <IDENTIFIER> = <EXPRESSION> # Argument
}
```

For example, to deploy a single (virtual) server in AWS, known as an EC2 Instance, use the aws_instance resource in main.tf as follows:

```hcl
resource "aws_instance" "example" {
  ami           = "ami-0b6c6ebed2801a5cb"
  instance_type = "t2.micro"
}
```

In our example, we are using an AMI (Amazon Machine Image) for Ubuntu sourced from the AWS Marketplace. This image is "Free Tier" eligible, making it perfect for our labs. Keep in mind that aws_instance supports many other arguments that we will explore as we progress.

---

## Securing Access: The Security Group

A server without protection is a security risk. We will now create a security group (aws_security_group) to allow inbound traffic on the HTTP port (80). Add this block below your instance in the main.tf file:

```hcl
resource "aws_security_group" "http_sg" {
  name        = "allow-http"
  description = "Allow HTTP inbound traffic"
  vpc_id      = "vpc-0887c42cb29f52140"

  ingress {
    description = "HTTP port anywhere"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # default vpc
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
```

Now, we must link the security group we just defined to our EC2 instance. To do this, we add the vpc_security_group_ids argument inside the aws_instance resource block. This tells AWS that our server should follow the rules defined in our "allow_http" group.

```hcl
resource "aws_instance" "ec2-test" {
  ami           = "ami-0b6c6ebed2801a5cb"
  instance_type = "t2.micro"
  security_groups = [aws_security_group.http_sg.name]
}
```

To make our server more functional, we will use the user_data argument. This allows us to run a script when the machine boots for the first time. In this lab, we will install the Apache web server (apache2), start it, and create a simple HTML page displaying "Hello World." Add these lines to your aws_instance block:

```hcl
resource "aws_instance" "ec2-test" {
  ami           = "ami-0b6c6ebed2801a5cb"
  instance_type = "t2.micro"
  security_groups = [aws_security_group.http_sg.name]
  user_data = <<-EOF
              #!/bin/bash
              apt update -y
              apt install -y apache2
              systemctl start apache2
              systemctl enable apache2
              echo "Hello, World!" > /var/www/html/index.html
              EOF
}
```

---

Our infrastructure is ready on paper; now it's time to bring it to life! The very first command to run in your terminal is:

```shell
terraform init
```

<!-- IMAGE 2: Place here -->

Once initialization is complete, don't rush! The next command is arguably the most important one in your workflow:

```shell
terraform plan
```

Think of it as a "dry run" or a preview. Terraform compares your code with the current state of your cloud account and shows you exactly what it intends to do. It will highlight:

- `+ create`: resources that will be added (our instance and security group).
- `~ update`: changes to existing resources.
- `- destroy`: resources that will be removed.

<!-- IMAGE 3: Place here -->

Once you have reviewed and validated the plan, it's time for actual execution. Run the following command to let Terraform start provisioning your resources on AWS:

```shell
terraform apply
```

Note: Terraform will ask for one final confirmation. Type `yes` to proceed. Within seconds, your EC2 instance and security group will be live and ready to go!

<!-- IMAGE 4: Place here -->

Finally, we added an output block to our code to automatically display the ID of the newly created instance in the terminal once the deployment is finished.

```hcl
output "instance_id" {
  value = aws_instance.ec2-test.id
}
```

<!-- IMAGE 5: Place here -->

The terminal says it's done, but nothing beats visual proof. Log in to your AWS Console, navigate to the EC2 service, and you will see your "Terraform-Series-Server" instance in a "Running" state.

Even better: grab the public IP address of your instance, paste it into your browser, and you should see: "Hello World".

Congratulations, you have just deployed your first automated server!

<!-- IMAGE 6: Place here -->

---

See the complete code:

```hcl
provider "aws" {
  region = "us-east-1"
}

resource "aws_instance" "ec2-test" {
  ami           = "ami-0b6c6ebed2801a5cb"
  instance_type = "t2.micro"
  security_groups = [aws_security_group.http_sg.name]
  user_data = <<-EOF
              #!/bin/bash
              apt update -y
              apt install -y apache2
              systemctl start apache2
              systemctl enable apache2
              echo "Hello World!" > /var/www/html/index.html
              EOF
  tags = {
    Name = "learn-terraform e"
  }
}

resource "aws_security_group" "http_sg" {
  name        = "allow-http"
  description = "Allow HTTP inbound traffic"
  vpc_id      = "vpc-0887c42cb29f52140"

  ingress {
    description = "HTTP port anywhere"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

output "instance_id" {
  value = aws_instance.ec2-test.id
}
```
Architecture Image ! 

![alt text](image.png)