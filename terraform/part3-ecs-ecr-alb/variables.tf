variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "us-east-1"
}

variable "flask_repo_name" {
  description = "ECR repository name for Flask backend"
  type        = string
  default     = "part3-flask-backend"
}

variable "express_repo_name" {
  description = "ECR repository name for Express frontend"
  type        = string
  default     = "part3-express-frontend"
}
