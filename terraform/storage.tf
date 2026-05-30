resource "aws_s3_bucket" "backup_bucket" {
  bucket = "backupdb"
  tags   = { Name = "MigrationBackup" }
}

resource "aws_dynamodb_table" "migration_logs" {
  name         = "migration-logs"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "id"
  attribute {
    name = "id"
    type = "S"
  }
  tags = { Name = "MigrationLogs" }
}