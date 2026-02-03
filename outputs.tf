output "instance_public_ip" {
  description = "Public IP address of the k3s instance"
  value       = aws_instance.k3s.public_ip
}

output "instance_id" {
  description = "ID of the EC2 instance"
  value       = aws_instance.k3s.id
}

output "ssh_command" {
  description = "SSH command to connect to the instance"
  value       = "ssh -i ${var.private_key_path} ubuntu@${aws_instance.k3s.public_ip}"
}

output "kubeconfig_command" {
  description = "Command to fetch kubeconfig from the instance"
  value       = "scp -i ${var.private_key_path} ubuntu@${aws_instance.k3s.public_ip}:/etc/rancher/k3s/k3s.yaml ./kubeconfig.yaml && sed -i '' 's/127.0.0.1/${aws_instance.k3s.public_ip}/g' ./kubeconfig.yaml"
}
