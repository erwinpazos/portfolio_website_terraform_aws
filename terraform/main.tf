# terraform/main.tf

terraform {
  required_version = ">= 1.0"
  
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Optional: S3 backend to store Terraform state
  # Uncomment after manually creating the bucket
  # backend "s3" {
  #   bucket = "your-terraform-state-bucket"
  #   key    = "portfolio/terraform.tfstate"
  #   region = "eu-west-3"
  # }
}

provider "aws" {
  region = var.aws_region
}

# AWS Provider for us-east-1 (required for ACM with CloudFront)
provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"
}

# S3 bucket to host the static website
resource "aws_s3_bucket" "portfolio_bucket" {
  bucket = var.bucket_name

  tags = {
    Name        = "Portfolio Website"
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}

# Static website configuration
resource "aws_s3_bucket_website_configuration" "portfolio_website" {
  bucket = aws_s3_bucket.portfolio_bucket.id

  index_document {
    suffix = "index.html"
  }

  error_document {
    key = "index.html"  # For SPAs
  }
}

# Block public access (CloudFront will access via OAI)
resource "aws_s3_bucket_public_access_block" "portfolio_bucket_pab" {
  bucket = aws_s3_bucket.portfolio_bucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# CloudFront Origin Access Identity
resource "aws_cloudfront_origin_access_identity" "portfolio_oai" {
  comment = "OAI for portfolio website"
}

# S3 bucket policy to allow CloudFront access
resource "aws_s3_bucket_policy" "portfolio_bucket_policy" {
  bucket = aws_s3_bucket.portfolio_bucket.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowCloudFrontOAI"
        Effect = "Allow"
        Principal = {
          AWS = aws_cloudfront_origin_access_identity.portfolio_oai.iam_arn
        }
        Action   = "s3:GetObject"
        Resource = "${aws_s3_bucket.portfolio_bucket.arn}/*"
      }
    ]
  })
}

# SSL/TLS Certificate (for custom domain)
# Uncomment if you have a domain
# resource "aws_acm_certificate" "portfolio_cert" {
#   provider          = aws.us_east_1  # ACM must be in us-east-1 for CloudFront
#   domain_name       = var.domain_name
#   validation_method = "DNS"
#
#   subject_alternative_names = [
#     "www.${var.domain_name}"
#   ]
#
#   tags = {
#     Name = "Portfolio Certificate"
#   }
#
#   lifecycle {
#     create_before_destroy = true
#   }
# }

# CloudFront Distribution
resource "aws_cloudfront_distribution" "portfolio_distribution" {
  enabled             = true
  is_ipv6_enabled     = true
  default_root_object = "index.html"
  price_class         = "PriceClass_100"  # USA, Canada, Europe
  comment             = "Portfolio Website Distribution"

  # Custom domain (uncomment if needed)
  # aliases = [var.domain_name, "www.${var.domain_name}"]

  origin {
    domain_name = aws_s3_bucket.portfolio_bucket.bucket_regional_domain_name
    origin_id   = "S3-Portfolio"

    s3_origin_config {
      origin_access_identity = aws_cloudfront_origin_access_identity.portfolio_oai.cloudfront_access_identity_path
    }
  }

  default_cache_behavior {
    allowed_methods  = ["GET", "HEAD", "OPTIONS"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = "S3-Portfolio"

    forwarded_values {
      query_string = false
      cookies {
        forward = "none"
      }
    }

    viewer_protocol_policy = "redirect-to-https"
    min_ttl                = 0
    default_ttl            = 3600
    max_ttl                = 86400
    compress               = true
  }

  # Error handling for SPAs
  custom_error_response {
    error_code         = 404
    response_code      = 200
    response_page_path = "/index.html"
  }

  custom_error_response {
    error_code         = 403
    response_code      = 200
    response_page_path = "/index.html"
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  # SSL Certificate
  viewer_certificate {
    cloudfront_default_certificate = true
    # For custom domain, use:
    # acm_certificate_arn      = aws_acm_certificate.portfolio_cert.arn
    # ssl_support_method       = "sni-only"
    # minimum_protocol_version = "TLSv1.2_2021"
  }

  tags = {
    Name        = "Portfolio CloudFront"
    Environment = "Production"
  }
}

# Route 53 (uncomment for custom domain)
# resource "aws_route53_zone" "portfolio_zone" {
#   name = var.domain_name
# }
#
# resource "aws_route53_record" "portfolio_root" {
#   zone_id = aws_route53_zone.portfolio_zone.zone_id
#   name    = var.domain_name
#   type    = "A"
#
#   alias {
#     name                   = aws_cloudfront_distribution.portfolio_distribution.domain_name
#     zone_id                = aws_cloudfront_distribution.portfolio_distribution.hosted_zone_id
#     evaluate_target_health = false
#   }
# }
#
# resource "aws_route53_record" "portfolio_www" {
#   zone_id = aws_route53_zone.portfolio_zone.zone_id
#   name    = "www.${var.domain_name}"
#   type    = "A"
#
#   alias {
#     name                   = aws_cloudfront_distribution.portfolio_distribution.domain_name
#     zone_id                = aws_cloudfront_distribution.portfolio_distribution.hosted_zone_id
#     evaluate_target_health = false
#   }
# }