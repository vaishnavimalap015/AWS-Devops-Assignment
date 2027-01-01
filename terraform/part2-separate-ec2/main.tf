data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
}

# Custom VPC & Networking
resource "aws_vpc" "part2_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "part2-vpc"
  }
}

resource "aws_internet_gateway" "part2_igw" {
  vpc_id = aws_vpc.part2_vpc.id

  tags = {
    Name = "part2-igw"
  }
}

resource "aws_subnet" "part2_public_subnet" {
  vpc_id                  = aws_vpc.part2_vpc.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true
  availability_zone       = "${var.aws_region}a"

  tags = {
    Name = "part2-public-subnet"
  }
}

resource "aws_route_table" "part2_public_rt" {
  vpc_id = aws_vpc.part2_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.part2_igw.id
  }

  tags = {
    Name = "part2-public-rt"
  }
}

resource "aws_route_table_association" "part2_rta" {
  subnet_id      = aws_subnet.part2_public_subnet.id
  route_table_id = aws_route_table.part2_public_rt.id
}

# Security Group for Express Frontend
resource "aws_security_group" "frontend_sg" {
  name        = "part2-express-frontend-sg"
  description = "Allow SSH and HTTP port 3000 to Express Frontend"
  vpc_id      = aws_vpc.part2_vpc.id

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Express Frontend"
    from_port   = 3000
    to_port     = 3000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "part2-express-frontend-sg"
  }
}

# Security Group for Flask Backend (allows Frontend SG + Public on 5000)
resource "aws_security_group" "backend_sg" {
  name        = "part2-flask-backend-sg"
  description = "Allow SSH, inter-instance access from Frontend SG, and public port 5000"
  vpc_id      = aws_vpc.part2_vpc.id

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description     = "Flask from Express Frontend SG"
    from_port       = 5000
    to_port         = 5000
    protocol        = "tcp"
    security_groups = [aws_security_group.frontend_sg.id]
  }

  ingress {
    description = "Public access to Flask"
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

  tags = {
    Name = "part2-flask-backend-sg"
  }
}

# EC2 Instance 1: Flask Backend
resource "aws_instance" "flask_backend" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.part2_public_subnet.id
  vpc_security_group_ids      = [aws_security_group.backend_sg.id]
  user_data_replace_on_change = true

  user_data = <<-EOF
#!/bin/bash
set -e
apt-get update -y
apt-get install -y git python3 python3-pip python3-venv

cd /home/ubuntu
rm -rf AWS-Devops-Assignment
git clone ${var.repo_url}
cd AWS-Devops-Assignment/flask-backend

python3 -m venv venv
./venv/bin/pip install flask
nohup ./venv/bin/python3 app.py > /var/log/flask.log 2>&1 &
EOF

  tags = {
    Name = "Part2-Flask-Backend"
  }
}

# EC2 Instance 2: Express Frontend
resource "aws_instance" "express_frontend" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.part2_public_subnet.id
  vpc_security_group_ids      = [aws_security_group.frontend_sg.id]
  user_data_replace_on_change = true
  depends_on                  = [aws_instance.flask_backend]

  user_data = <<-EOF
#!/bin/bash
set -e
apt-get update -y
apt-get install -y git nodejs npm

cd /home/ubuntu
rm -rf AWS-Devops-Assignment
git clone ${var.repo_url}
cd AWS-Devops-Assignment/express-frontend

npm install
export BACKEND_URL="http://${aws_instance.flask_backend.private_ip}:5000"
nohup node index.js > /var/log/express.log 2>&1 &
EOF

  tags = {
    Name = "Part2-Express-Frontend"
  }
}
