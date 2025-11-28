# terraform/outputs.tf

output "s3_bucket_name" {
  description = "S3 bucket name"
  value       = aws_s3_bucket.portfolio_bucket.id
}

output "s3_bucket_arn" {
  description = "S3 bucket ARN"
  value       = aws_s3_bucket.portfolio_bucket.arn
}

output "cloudfront_distribution_id" {
  description = "CloudFront distribution ID"
  value       = aws_cloudfront_distribution.portfolio_distribution.id
}

output "cloudfront_domain_name" {
  description = "CloudFront URL of the website"
  value       = "https://${aws_cloudfront_distribution.portfolio_distribution.domain_name}"
}

output "website_url" {
  description = "Final website URL"
  value       = "https://${aws_cloudfront_distribution.portfolio_distribution.domain_name}"
}