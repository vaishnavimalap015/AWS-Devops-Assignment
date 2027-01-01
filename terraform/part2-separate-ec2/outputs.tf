output "flask_public_ip" {
  description = "Public IP of Flask Backend EC2"
  value       = aws_instance.flask_backend.public_ip
}

output "flask_private_ip" {
  description = "Private IP of Flask Backend EC2"
  value       = aws_instance.flask_backend.private_ip
}

output "express_public_ip" {
  description = "Public IP of Express Frontend EC2"
  value       = aws_instance.express_frontend.public_ip
}

output "flask_backend_url" {
  description = "URL for Flask Backend"
  value       = "http://${aws_instance.flask_backend.public_ip}:5000"
}

output "express_frontend_url" {
  description = "URL for Express Frontend"
  value       = "http://${aws_instance.express_frontend.public_ip}:3000"
}
