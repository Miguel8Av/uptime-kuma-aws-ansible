terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

variable "aws_region" {
  default = "us-east-1"
}

variable "key_name" {
  description = "Nombre del Key Pair en AWS (sin .pem)"
  type        = string
}

variable "my_ip" {
  description = "Tu IP pública para SSH"
  type        = string
}

resource "aws_security_group" "uptime_kuma_sg" {
  name        = "uptime-kuma-sg"
  description = "Permite SSH y acceso web a Uptime Kuma"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
    description = "SSH desde administrador"
  }

  ingress {
    from_port   = 3001
    to_port     = 3001
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Uptime Kuma web"
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "HTTP"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name     = "uptime-kuma-sg"
    Proyecto = "AdminRedes"
  }
}

resource "aws_instance" "uptime_kuma_server" {
  ami                    = "ami-0c7217cdde317cfec"
  instance_type          = "t3.micro"
  key_name               = var.key_name
  vpc_security_group_ids = [aws_security_group.uptime_kuma_sg.id]

  root_block_device {
    volume_size = 20
    volume_type = "gp3"
  }

  tags = {
    Name     = "uptime-kuma-server"
    Proyecto = "AdminRedes"
  }
}

output "public_ip" {
  value = aws_instance.uptime_kuma_server.public_ip
}

output "url_uptime_kuma" {
  value = "http://${aws_instance.uptime_kuma_server.public_ip}:3001"
}

output "ssh_command" {
  value = "ssh -i ~/.ssh/mi-llave-proyecto.pem ubuntu@${aws_instance.uptime_kuma_server.public_ip}"
}
