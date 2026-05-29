# =========================
# TERRAFORM + AWS PROVIDER
# =========================

terraform {

  required_providers {

    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }

  }

}

provider "aws" {

  access_key = "test"
  secret_key = "test"

  region = "us-east-1"

  skip_credentials_validation = true
  skip_requesting_account_id  = true
  skip_metadata_api_check     = true

  s3_use_path_style = true

  endpoints {

    s3         = "http://localhost:4566"
    ec2        = "http://localhost:4566"
    iam        = "http://localhost:4566"
    dynamodb   = "http://localhost:4566"
    logs       = "http://localhost:4566"
    sts        = "http://localhost:4566"

  }

}

# =========================
# VPC
# =========================

resource "aws_vpc" "main_vpc" {

  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "cloud-vpc"
  }

}

# =========================
# SUBNET
# =========================

resource "aws_subnet" "public_subnet" {

  vpc_id                  = aws_vpc.main_vpc.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true

  tags = {
    Name = "public-subnet"
  }

}

# =========================
# INTERNET GATEWAY
# =========================

resource "aws_internet_gateway" "igw" {

  vpc_id = aws_vpc.main_vpc.id

  tags = {
    Name = "cloud-igw"
  }

}

# =========================
# ROUTE TABLE
# =========================

resource "aws_route_table" "public_rt" {

  vpc_id = aws_vpc.main_vpc.id

  route {

    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id

  }

  tags = {
    Name = "public-route-table"
  }

}

resource "aws_route_table_association" "rt_assoc" {

  subnet_id      = aws_subnet.public_subnet.id
  route_table_id = aws_route_table.public_rt.id

}

# =========================
# SECURITY GROUP
# =========================

resource "aws_security_group" "web_sg" {

  name   = "web-sg"
  vpc_id = aws_vpc.main_vpc.id

  ingress {

    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]

  }

  ingress {

    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]

  }

  ingress {

    from_port   = 9000
    to_port     = 9000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]

  }

  ingress {

    from_port   = 1433
    to_port     = 1433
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
    Name = "web-security-group"
  }

}

# =========================
# S3 BACKUP
# =========================

resource "aws_s3_bucket" "backup_bucket" {

  bucket = "backupdb"

  tags = {
    Name = "MigrationBackup"
  }

}

# =========================
# IAM USER
# =========================

resource "aws_iam_user" "cloud_admin" {

  name = "cloud-admin"

}

# =========================
# IAM ROLE
# =========================

resource "aws_iam_role" "ec2_role" {

  name = "ec2-role"

  assume_role_policy = jsonencode({

    Version = "2012-10-17"

    Statement = [

      {

        Action = "sts:AssumeRole"
        Effect = "Allow"

        Principal = {
          Service = "ec2.amazonaws.com"
        }

      }

    ]

  })

}

# =========================
# DYNAMODB
# =========================

resource "aws_dynamodb_table" "migration_logs" {

  name         = "migration-logs"
  billing_mode = "PAY_PER_REQUEST"

  hash_key = "id"

  attribute {

    name = "id"
    type = "S"

  }

  tags = {
    Name = "MigrationLogs"
  }

}

# =========================
# CLOUDWATCH LOGS
# =========================

resource "aws_cloudwatch_log_group" "web_logs" {

  name              = "/cloud/webdt3"
  retention_in_days = 7

}

# =========================
# OUTPUTS
# =========================

output "vpc_id" {

  value = aws_vpc.main_vpc.id

}

output "subnet_id" {

  value = aws_subnet.public_subnet.id

}

output "bucket_name" {

  value = aws_s3_bucket.backup_bucket.bucket

}