output "s3_bucket_name" {
  description = "The name of the S3 bucket"
  value       = aws_s3_bucket.portfolio_bucket.id
}

output "s3_bucket_arn" {
  description = "The ARN of the S3 bucket"
  value       = aws_s3_bucket.portfolio_bucket.arn
}

output "cloudfront_distribution_id" {
  description = "The ID of the CloudFront distribution"
  value       = aws_cloudfront_distribution.portfolio_distribution.id
}

output "cloudfront_domain_name" {
  description = "The CloudFront domain name"
  value       = "https://${aws_cloudfront_distribution.portfolio_distribution.domain_name}"
}

output "website_url" {
  description = "The final website URL"
  value       = "https://${aws_cloudfront_distribution.portfolio_distribution.domain_name}"
}