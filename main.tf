
provider "aws" {
    region = "eu-central-1"

}

variable "subnet_cidr_block" {
  description = "The CIDR block for the development subnet"
  type        = string
}

variable "vpc_cidr_block" {
  description = "The CIDR block for the development VPC"
  type        = string
}



variable "avail_zone" {
  description = "The availability zone for the subnet"
  type        = string
}

variable "env_prefix" {
  description = "The name of the environment"
  type        = string
}

variable "my_ip" {
  description = "Your public IP address"
  type        = string
}

variable "instance_type" {
  description = "The instance type for the EC2 instance"
  type        = string
  
}

variable "public_key_path" {
  description = "The path to the public key file"
  type        = string
}

variable "script_path" {
  description = "The path to the script file"
  type        = string
  default     = "./entry-script.sh"
}

variable "private_key_path" {
  description = "The path to the private key file"
  type        = string
  default     = "~/.ssh/id_rsa"
}

# Create a VPC
resource "aws_vpc" "myapp-vpc" {
  cidr_block = var.vpc_cidr_block
  tags = {
    Name = "${var.env_prefix}-vpc"
  }
}

resource "aws_subnet" "myapp-subnet-1" {
  vpc_id            = aws_vpc.myapp-vpc.id
  cidr_block        = var.subnet_cidr_block
  availability_zone = var.avail_zone
  tags = {
    Name = "${var.env_prefix}-subnet-1"
  }

}

resource "aws_route_table" "myapp-route-table" {
  vpc_id = aws_vpc.myapp-vpc.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.myapp-igw.id
  }
  tags = {
    Name = "${var.env_prefix}-route-table"
  }
}

resource "aws_internet_gateway" "myapp-igw" {
  vpc_id = aws_vpc.myapp-vpc.id
  tags = {
    Name = "${var.env_prefix}-igw"
  }
}

resource "aws_route_table_association" "a-rtp-subnet" {
  subnet_id      = aws_subnet.myapp-subnet-1.id
  route_table_id = aws_route_table.myapp-route-table.id
}

resource "aws_security_group" "myapp-sg" {
  name        = "${var.env_prefix}-sg"
  description = "Allow SSH and HTTP inbound traffic"
  vpc_id      = aws_vpc.myapp-vpc.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "TCP"
    cidr_blocks = [var.my_ip]
    }

    ingress {
    from_port   = 8080
    to_port     = 8080
    protocol    = "TCP"
    cidr_blocks = ["0.0.0.0/0"]
    }

    egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    prefix_list_ids = []
    }
}


data "aws_ami" "latest_amazon-linux-image" {
  most_recent = true
  owners      = ["amazon"] # Canonical

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-kernel-*-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

output "aws_ami_id" {
  value = data.aws_ami.latest_amazon-linux-image.id
}

output "ec2_public_ip" {
  value = aws_instance.myapp-server.public_ip
}


resource "aws_key_pair" "ssh-key" {
  key_name   = "server-key"
  public_key = file(var.public_key_path)
}

/* 
resource "aws_instance" "myapp-server" {
  ami                    = data.aws_ami.latest_amazon-linux-image.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.myapp-subnet-1.id
  vpc_security_group_ids = [aws_security_group.myapp-sg.id]
  availability_zone      = var.avail_zone
  associate_public_ip_address = true
  key_name               = aws_key_pair.ssh-key.key_name

  user_data = <<-EOF
#!/bin/bash
set -euxo pipefail

# System aktualisieren
dnf update -y

# Docker installieren
dnf install -y docker

# Docker starten und beim Systemstart aktivieren
systemctl enable --now docker

# ec2-user zur Docker-Gruppe hinzufügen
usermod -aG docker ec2-user

# Nginx-Container starten
docker run -d --name nginx -p 8080:80 nginx
EOF

  # EC2-Instanz bei Änderung des User Data ersetzen
  user_data_replace_on_change = true

  tags = {
    Name = "${var.env_prefix}-server"
  }
}
*/


resource "aws_instance" "myapp-server" {
  ami                    = data.aws_ami.latest_amazon-linux-image.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.myapp-subnet-1.id
  vpc_security_group_ids = [aws_security_group.myapp-sg.id]
  availability_zone      = var.avail_zone
  associate_public_ip_address = true
  key_name               = aws_key_pair.ssh-key.key_name

  #user_data =file(var.script_path)

  # EC2-Instanz bei Änderung des User Data ersetzen
  user_data_replace_on_change = true

  connection {
    type        = "ssh"
    user        = "ec2-user"
    private_key = file(var.private_key_path)
    host        = self.public_ip
  }

  provisioner "file" {
    source      = var.script_path
    destination = "/home/ec2-user/entry-script.sh"
  }

  provisioner "remote-exec" {
    script = "entry-script.sh"
  }

prosioner "local-exec" {
    command = "echo ${self.public_ip} > public_ip.txt"
  }

  tags = {
    Name = "${var.env_prefix}-server"
  }
}