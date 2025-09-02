provider "aws" {
  region = "us-east-1"   # First region
  alias  = "useast1"
}

provider "aws" {
  region = "us-west-2"   # Second region
  alias  = "uswest2"
}

# -------------------------
# Security Group (allow SSH + HTTP)
# -------------------------
resource "aws_security_group" "nginx_sg_useast1" {
  provider    = aws.useast1
  name        = "nginx-sg-useast1"
  description = "Allow SSH and HTTP"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_security_group" "nginx_sg_uswest2" {
  provider    = aws.uswest2
  name        = "nginx-sg-uswest2"
  description = "Allow SSH and HTTP"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# -------------------------
# EC2 Instance in us-east-1
# -------------------------
resource "aws_instance" "nginx_us_east_1" {
  provider          = aws.useast1
  ami               = "ami-08c40ec9ead489470" # Amazon Linux 2 AMI (us-east-1)
  instance_type     = "t2.micro"
  security_groups   = [aws_security_group.nginx_sg_useast1.name]

  user_data = <<-EOF
              #!/bin/bash
              sudo yum update -y
              sudo amazon-linux-extras install -y nginx1
              sudo systemctl enable nginx
              sudo systemctl start nginx
              echo "Hello from us-east-1 Nginx Server!" > /usr/share/nginx/html/index.html
              EOF

  tags = {
    Name = "Nginx-Server-USEast1"
  }
}

# -------------------------
# EC2 Instance in us-west-2
# -------------------------
resource "aws_instance" "nginx_us_west_2" {
  provider          = aws.uswest2
  ami               = "ami-0d593311db5abb72b" # Amazon Linux 2 AMI (us-west-2)
  instance_type     = "t2.micro"
  security_groups   = [aws_security_group.nginx_sg_uswest2.name]

  user_data = <<-EOF
              #!/bin/bash
              sudo yum update -y
              sudo amazon-linux-extras install -y nginx1
              sudo systemctl enable nginx
              sudo systemctl start nginx
              echo "Hello from us-west-2 Nginx Server!" > /usr/share/nginx/html/index.html
              EOF

  tags = {
    Name = "Nginx-Server-USWest2"
  }
}

# -------------------------
# Output Public IPs
# -------------------------
output "us_east_1_public_ip" {
  value = aws_instance.nginx_us_east_1.public_ip
}

output "us_west_2_public_ip" {
  value = aws_instance.nginx_us_west_2.public_ip
}
