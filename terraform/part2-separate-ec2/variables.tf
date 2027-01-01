variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "us-east-1"
}

variable "instance_type" {
  description = "Free Tier eligible EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "repo_url" {
  description = "GitHub repository URL"
  type        = string
  default     = "https://github.com/vaishnavimalap015/AWS-Devops-Assignment.git"
}
