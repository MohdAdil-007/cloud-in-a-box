output "instance_public_ip" {
  description = "Public IPv4 address of the provisioned EC2 instance"
  value       = aws_instance.web_server.public_ip
}

output "website_url" {
  description = "HTTP URL for the live Cloud-in-a-Box telemetry dashboard"
  value       = "http://${aws_instance.web_server.public_ip}"
}
