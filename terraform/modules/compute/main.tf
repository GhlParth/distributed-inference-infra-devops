resource "aws_security_group" "api_gateway_sg" {
  name        = "${var.environment_name}-api-gateway-sg"
  description = "Allow inbound HTTP and SSH"
  vpc_id      = var.vpc_id

  ingress {
    description = "HTTP from anywhere"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "SSH from anywhere"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.environment_name}-api-gateway-sg"
  }
}

resource "aws_security_group" "private_workers_sg" {
  name        = "${var.environment_name}-workers-sg"
  description = "Allow internal traffic"
  vpc_id      = var.vpc_id

  ingress {
    description     = "SSH from Bastion"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.api_gateway_sg.id]
  }

  ingress {
    description     = "HTTP from API Gateway"
    from_port       = 3111
    to_port         = 3111
    protocol        = "tcp"
    security_groups = [aws_security_group.api_gateway_sg.id]
  }

  ingress {
    description = "RPC Websocket within workers SG"
    from_port   = 49134
    to_port     = 49134
    protocol    = "tcp"
    self        = true
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.environment_name}-workers-sg"
  }
}

resource "aws_instance" "nginx_api_gateway" {
  ami           = var.ami_id
  instance_type = var.instance_type
  subnet_id     = var.public_subnet_id
  key_name      = var.key_name

  vpc_security_group_ids = [aws_security_group.api_gateway_sg.id]

  user_data = var.user_data_api_gateway

  tags = {
    Name = "${var.environment_name}-api-gateway"
  }
}

resource "aws_instance" "nodejs_caller_worker" {
  ami           = var.ami_id
  instance_type = var.instance_type
  subnet_id     = var.private_subnet_id
  private_ip    = var.vm2_private_ip
  key_name      = var.key_name

  vpc_security_group_ids = [aws_security_group.private_workers_sg.id]

  user_data = var.user_data_vm2

  tags = {
    Name = "${var.environment_name}-vm2-caller"
  }
}

resource "aws_instance" "python_inference_worker" {
  ami           = var.ami_id
  instance_type = var.instance_type
  subnet_id     = var.private_subnet_id
  private_ip    = var.vm3_private_ip
  key_name      = var.key_name

  vpc_security_group_ids = [aws_security_group.private_workers_sg.id]

  user_data = var.user_data_vm3

  tags = {
    Name = "${var.environment_name}-vm3-inference"
  }
}
