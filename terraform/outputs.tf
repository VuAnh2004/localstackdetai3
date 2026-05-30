output "vpc_id"      { value = aws_vpc.main_vpc.id }
output "subnet_id"   { value = aws_subnet.public_subnet.id }
output "bucket_name" { value = aws_s3_bucket.backup_bucket.bucket }