variable "environment_name" {
  type = string
}
variable "vpc_id" {
  type = string
}
variable "public_subnet_id" {
  type = string
}
variable "private_subnet_id" {
  type = string
}
variable "ami_id" {
  type = string
}
variable "instance_type" {
  type = string
}
variable "key_name" {
  type = string
}
variable "vm2_private_ip" {
  type = string
}
variable "vm3_private_ip" {
  type = string
}
variable "user_data_api_gateway" {
  type = string
}
variable "user_data_vm2" {
  type = string
}
variable "user_data_vm3" {
  type = string
}
