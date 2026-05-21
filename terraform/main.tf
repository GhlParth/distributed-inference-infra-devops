provider "aws" {
  region = var.aws_region
}

module "networking" {
  source              = "./modules/networking"
  vpc_cidr            = var.vpc_cidr
  public_subnet_cidr  = var.public_subnet_cidr
  private_subnet_cidr = var.private_subnet_cidr
  availability_zone   = var.availability_zone
  environment_name    = var.environment_name
}

resource "tls_private_key" "inference_ssh_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "inference_key_pair" {
  key_name   = "devops-quickstart-key"
  public_key = tls_private_key.inference_ssh_key.public_key_openssh
}

resource "local_file" "inference_private_key_file" {
  content         = tls_private_key.inference_ssh_key.private_key_pem
  filename        = "${path.module}/devops-quickstart-key.pem"
  file_permission = "0400"
}

module "compute" {
  source            = "./modules/compute"
  environment_name  = var.environment_name
  vpc_id            = module.networking.vpc_id
  public_subnet_id  = module.networking.public_subnet_id
  private_subnet_id = module.networking.private_subnet_id
  ami_id            = var.ami_id
  instance_type     = var.instance_type
  key_name          = aws_key_pair.inference_key_pair.key_name
  vm2_private_ip    = var.vm2_private_ip
  vm3_private_ip    = var.vm3_private_ip

  user_data_api_gateway = templatefile("${path.module}/scripts/api_gateway_user_data.sh", {
    vm2_private_ip = var.vm2_private_ip
  })

  user_data_vm2 = templatefile("${path.module}/scripts/vm2_user_data.sh", {})

  user_data_vm3 = templatefile("${path.module}/scripts/vm3_user_data.sh", {
    vm2_private_ip = var.vm2_private_ip
  })
}
