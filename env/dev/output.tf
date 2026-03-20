output "alb_dns_name" {
  value = aws_lb.web_alb.dns_name
  description = "public url for our cluster web server"
}

output "dynamo_db_state_table" {
  value = aws_dynamodb_table.terraform_locks.name
  description = "name of the dynamodb table"
}
output "s3_state_bucket" {
  value = aws_s3_bucket.tf_state.bucket_domain_name
}
