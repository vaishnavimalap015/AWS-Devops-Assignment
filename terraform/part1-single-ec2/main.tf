data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
}

resource "aws_security_group" "single_ec2_sg" {
  name        = "part1-single-ec2-sg"
  description = "Allow SSH, Flask (5000), and Express (3000)"

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Flask Backend"
    from_port   = 5000
    to_port     = 5000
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
    Name = "part1-single-ec2-sg"
  }
}

resource "aws_instance" "app_server" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  vpc_security_group_ids      = [aws_security_group.single_ec2_sg.id]
  user_data_replace_on_change = true

  user_data = <<-EOF
#!/bin/bash
set -e
apt-get update -y
apt-get install -y git python3 python3-pip python3-venv nodejs npm

cd /home/ubuntu
rm -rf AWS-Devops-Assignment
git clone https://github.com/vaishnavimalap015/AWS-Devops-Assignment.git
cd AWS-Devops-Assignment

# Start Flask Backend on port 5000
cd flask-backend
python3 -m venv venv
./venv/bin/pip install flask
nohup ./venv/bin/python3 app.py > /var/log/flask.log 2>&1 &

# Start Express Frontend on port 3000
cd ../express-frontend
npm install
export BACKEND_URL="http://localhost:5000"
nohup node index.js > /var/log/express.log 2>&1 &
EOF

  tags = {
    Name = "Part1-Single-EC2-Flask-Express"
  }
}
