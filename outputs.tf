output "instance_id" {
  value = aws_instance.terraops-web.id
}

output "public_ip" {
  value = aws_instance.terraops-web.public_ip
}

output "private_ip" {
  value = aws_instance.terraops-web.private_ip
}

output "public_dns" {
  value = aws_instance.terraops-web.public_dns
}

output "website_url" {
  value = "http://${aws_instance.terraops-web.public_ip}"
}

output "ssh_command" {
  value = "ssh -i ~/.ssh/terraops ec2-user@${aws_instance.terraops-web.public_ip}"
}