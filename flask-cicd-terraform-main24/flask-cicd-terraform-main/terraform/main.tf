provider "aws" {
  region = var.region
}

resource "aws_security_group" "flask_sg" {
  name = "flask_sg"

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 5000
    to_port     = 5000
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

resource "aws_instance" "flask_server" {
  ami           = "ami-0f58b397bc5c1f2e8"
  instance_type = "t2.micro"

  security_groups = [aws_security_group.flask_sg.name]

  user_data = <<-EOF
              #!/bin/bash
              apt update -y
              apt install docker.io git -y
              systemctl start docker

              git clone https://github.com/testing-git-bit/flask-cicd-terraform.git
              cd flask-cicd-terraform

              docker build -t flask-app .
              docker run -d -p 80:5000 flask-app
              EOF

  tags = {
    Name = "Flask-CICD"
  }
}