\# AWS DevOps Assignment — Flask \& Express Deployment with Terraform



This repository deploys a full-stack \*\*Flask (backend)\*\* and \*\*Express (frontend)\*\* application on AWS across three progressive architectures using \*\*Terraform\*\* and an \*\*S3 remote state backend\*\*.



\## Project Structure



AWS-Devops-Assignment/

├── flask-backend/

├── express-frontend/

└── terraform/

&#x20;   ├── part1-single-ec2/       # Single EC2 hosting both Flask \& Express

&#x20;   ├── part2-separate-ec2/     # Separate EC2 instances in a custom VPC

&#x20;   └── part3-ecs-ecr-alb/      # Docker, ECR, ECS Fargate, custom VPC \& ALB



\## Prerequisites \& Remote State



\- Region: us-east-1

\- Instance Type: t3.micro (Free Tier-eligible)

\- Terraform Remote State: S3 bucket vaishnavi-devops-tfstate-2026 with versioning enabled and separate state keys per part.

\- Tools: AWS CLI, Terraform (>= 1.11.0), Docker Desktop, Git.



\## Part 1: Single EC2 Instance (terraform/part1-single-ec2)



\- Architecture: One t3.micro Ubuntu EC2 instance with a security group opening ports 22 (SSH), 5000 (Flask), and 3000 (Express). A user\_data script installs Python, Node.js, clones this repository, and starts both services.

\- Commands:

&#x20; cd terraform/part1-single-ec2

&#x20; terraform init

&#x20; terraform plan

&#x20; terraform apply

\- Access:

&#x20; - Flask Backend: http://<PUBLIC\_IP>:5000

&#x20; - Express Frontend: http://<PUBLIC\_IP>:3000

\- Cleanup: terraform destroy



\## Part 2: Separate EC2 Instances (terraform/part2-separate-ec2)



\- Architecture: Custom VPC (10.0.0.0/16) with a public subnet, Internet Gateway, and route table. Two t3.micro EC2 instances:

&#x20; - Flask Backend (part2-flask-backend-sg): Allows SSH (22), inter-instance access on port 5000 from the frontend security group, and public port 5000.

&#x20; - Express Frontend (part2-express-frontend-sg): Allows SSH (22) and public port 3000, connecting to Flask via its private IP (BACKEND\_URL).

\- Commands:

&#x20; cd terraform/part2-separate-ec2

&#x20; terraform init

&#x20; terraform plan

&#x20; terraform apply

\- Access:

&#x20; - Flask Backend: http://<FLASK\_PUBLIC\_IP>:5000

&#x20; - Express Frontend: http://<EXPRESS\_PUBLIC\_IP>:3000

\- Cleanup: terraform destroy



\## Part 3: Docker, ECR, ECS Fargate \& ALB (terraform/part3-ecs-ecr-alb)



\- Architecture:

&#x20; - ECR: Two repositories (part3-flask-backend and part3-express-frontend).

&#x20; - VPC: Custom VPC (10.1.0.0/16) with two public subnets across two AZs, Internet Gateway, and security groups (part3-alb-sg and part3-ecs-tasks-sg).

&#x20; - ECS Fargate: Cluster part3-app-cluster running flask-service (port 5000) and express-service (port 3000).

&#x20; - ALB: Application Load Balancer (part3-app-alb) routing port 80 to Express and port 5000 to Flask.

\- Deployment:

&#x20; 1. Create ECR repositories:

&#x20;    cd terraform/part3-ecs-ecr-alb

&#x20;    terraform init

&#x20;    terraform apply -target="aws\_ecr\_repository.flask" -target="aws\_ecr\_repository.express"

&#x20; 2. Build and push Docker images to ECR:

&#x20;    $ecr\_password = aws ecr get-login-password --region us-east-1

&#x20;    docker login -u AWS -p $ecr\_password 962942593096.dkr.ecr.us-east-1.amazonaws.com

&#x20;    cd ../../flask-backend

&#x20;    docker build -t \[962942593096.dkr.ecr.us-east-1.amazonaws.com/part3-flask-backend:latest](https://962942593096.dkr.ecr.us-east-1.amazonaws.com/part3-flask-backend:latest) .

&#x20;    docker push \[962942593096.dkr.ecr.us-east-1.amazonaws.com/part3-flask-backend:latest](https://962942593096.dkr.ecr.us-east-1.amazonaws.com/part3-flask-backend:latest)

&#x20;    cd ../express-frontend

&#x20;    docker build -t \[962942593096.dkr.ecr.us-east-1.amazonaws.com/part3-express-frontend:latest](https://962942593096.dkr.ecr.us-east-1.amazonaws.com/part3-express-frontend:latest) .

&#x20;    docker push \[962942593096.dkr.ecr.us-east-1.amazonaws.com/part3-express-frontend:latest](https://962942593096.dkr.ecr.us-east-1.amazonaws.com/part3-express-frontend:latest)

&#x20; 3. Deploy VPC, ALB, and ECS services:

&#x20;    cd ../terraform/part3-ecs-ecr-alb

&#x20;    terraform plan

&#x20;    terraform apply

\- Access:

&#x20; - Express Frontend: http://<ALB\_DNS\_NAME>

&#x20; - Flask Backend: http://<ALB\_DNS\_NAME>:5000

\- Cleanup: terraform destroy

