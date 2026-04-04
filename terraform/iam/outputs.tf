output "github_actions_role_arn" {
  description = "ARN of the IAM Role for GitHub Actions (add as AWS_PORTFOLIO_ARN secret)"
  value       = aws_iam_role.github_actions.arn
}

output "terraform_state_bucket" {
  description = "S3 bucket for Terraform state"
  value       = aws_s3_bucket.state.id
}

output "terraform_lock_table" {
  description = "DynamoDB table for Terraform state locking"
  value       = aws_dynamodb_table.locks.name
}

output "website_bucket_name" {
  description = "S3 bucket name that will be used for the website"
  value       = local.website_bucket
}
