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
  value       = var.domain_name != "" ? "https://${var.domain_name}" : "https://${aws_cloudfront_distribution.portfolio_distribution.domain_name}"
}

output "domain_name" {
  description = "The custom domain name (if configured)"
  value       = var.domain_name != "" ? var.domain_name : null
}

output "route53_zone_id" {
  description = "The Route 53 hosted zone ID"
  value       = var.domain_name != "" ? (var.create_route53_zone ? aws_route53_zone.main[0].zone_id : data.aws_route53_zone.existing[0].zone_id) : null
}

output "certificate_arn" {
  description = "The ACM certificate ARN"
  value       = var.domain_name != "" ? aws_acm_certificate.cert[0].arn : null
}