output "api_gateway_public_ip" {
  value = aws_instance.nginx_api_gateway.public_ip
}

output "vm2_private_ip" {
  value = aws_instance.nodejs_caller_worker.private_ip
}

output "vm3_private_ip" {
  value = aws_instance.python_inference_worker.private_ip
}
