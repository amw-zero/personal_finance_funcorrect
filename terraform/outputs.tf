output "application_url" {
  description = "Application URL, available after the instance finishes building the image."
  value       = "http://${aws_instance.app.public_ip}"
}

output "instance_id" {
  description = "Use this ID to connect with AWS Systems Manager Session Manager."
  value       = aws_instance.app.id
}
