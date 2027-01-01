output "flask_ecr_url" {
  description = "ECR URL for Flask Backend"
  value       = aws_ecr_repository.flask.repository_url
}

output "express_ecr_url" {
  description = "ECR URL for Express Frontend"
  value       = aws_ecr_repository.express.repository_url
}

output "alb_express_url" {
  description = "Express Frontend via ALB"
  value       = "http://${aws_lb.main.dns_name}"
}

output "alb_flask_url" {
  description = "Flask Backend via ALB"
  value       = "http://${aws_lb.main.dns_name}:5000"
}
