output "instance_public_ip" {
  description = "Public IP of the EC2 instance"
  value       = aws_instance.app_server.public_ip
}

output "flask_backend_url" {
  description = "URL for Flask Backend"
  value       = "http://${aws_instance.app_server.public_ip}:5000"
}

output "express_frontend_url" {
  description = "URL for Express Frontend"
  value       = "http://${aws_instance.app_server.public_ip}:3000"
}
