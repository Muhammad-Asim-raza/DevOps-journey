output "bucket_names" {
  description = "Map of purpose to bucket name"
  value       = { for k, b in aws_s3_bucket.this : k => b.bucket }
}

output "bucket_arns" {
  value = [for b in aws_s3_bucket.this : b.arn]
}

output "log_group" {
  value = aws_cloudwatch_log_group.app.name
}

output "db_password_set" {
  description = "Shows sensitive handling without leaking the value"
  value       = var.db_password != null
}
