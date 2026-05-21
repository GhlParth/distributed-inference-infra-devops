output "vpc_id" {
  value = aws_vpc.inference_vpc.id
}

output "public_subnet_id" {
  value = aws_subnet.public_api_subnet.id
}

output "private_subnet_id" {
  value = aws_subnet.private_workers_subnet.id
}
