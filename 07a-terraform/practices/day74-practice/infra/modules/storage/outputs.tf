output "bucket_names" { value = [for b in aws_s3_bucket.this : b.bucket] }
output "log_group"    { value = aws_cloudwatch_log_group.app.name }
