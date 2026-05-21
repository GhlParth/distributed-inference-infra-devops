variable "aws_region" {
  default = "ap-south-1"
}
variable "environment_name" {
  default = "devops-quickstart"
}
variable "vpc_cidr" {
  default = "10.0.0.0/16"
}
variable "public_subnet_cidr" {
  default = "10.0.1.0/24"
}
variable "private_subnet_cidr" {
  default = "10.0.2.0/24"
}
variable "availability_zone" {
  default = "ap-south-1a"
}
variable "ami_id" {
  # Ubuntu 22.04 LTS in ap-south-1
  default = "ami-0a936bb624678fd88"
}
variable "instance_type" {
  default = "t3.micro"
}
variable "key_name" {
  description = "Name of the SSH key pair to use"
  type        = string
  default     = "my-key"
}
variable "vm2_private_ip" {
  default = "10.0.2.10"
}
variable "vm3_private_ip" {
  default = "10.0.2.11"
}
