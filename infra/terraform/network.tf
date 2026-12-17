# Sur floci, VPC, subnets et security groups sont stockés mais pas appliqués :
# ils servent à produire une configuration valide pour Fargate (réseau awsvpc).

resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name  = "pixelmart"
    owner = "team-platform"
  }
}

resource "aws_subnet" "private" {
  count = 2

  vpc_id            = aws_vpc.main.id
  cidr_block        = cidrsubnet(aws_vpc.main.cidr_block, 8, count.index) # 10.0.0.0/24, 10.0.1.0/24
  availability_zone = ["us-east-1a", "us-east-1b"][count.index]

  tags = {
    Name  = "pixelmart-private-${count.index}"
    owner = "team-platform"
  }
}

resource "aws_security_group" "services" {
  name        = "pixelmart-services"
  description = "Pixelmart ECS services and orders-db"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "HTTP services inside the VPC"
    from_port   = 8080
    to_port     = 8081
    protocol    = "tcp"
    cidr_blocks = [aws_vpc.main.cidr_block]
  }

  ingress {
    description = "PostgreSQL inside the VPC"
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = [aws_vpc.main.cidr_block]
  }

  egress {
    description = "All outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    owner = "team-platform"
  }
}

