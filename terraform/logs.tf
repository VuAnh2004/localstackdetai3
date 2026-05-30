resource "aws_cloudwatch_log_group" "web_logs" {
  name              = "/cloud/webdt3"
  retention_in_days = 7
}