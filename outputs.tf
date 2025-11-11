output "public_ip" {
  description = "Public IP of the EC2 instance"
  value       = aws_instance.web.public_ip
}

output "ssh_private_key_file" {
  description = "Private key file generated for SSH"
  value       = local_file.private_key.filename
}

output "web_url" {
  description = "URL to access nginx default page"
  value       = "http://${aws_instance.web.public_ip}"
}
