terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
  
  # Remote backend using the manually created S3 bucket
  backend "s3" {
    bucket = "your-unique-terraform-state-bucket"
    key    = "state/terraform.tfstate"
    region = "eu-west-3"
  }
}

provider "aws" {
  region = var.aws_region
}

# # Provider us-east-1 for AWS certifcate
# provider "aws" {
#   alias  = "us_east_1"
#   region = "us-east-1"
# }

# --- S3 BUCKET FOR HOSTING ---
resource "aws_s3_bucket" "portfolio_bucket" {
  bucket        = var.bucket_name
  force_destroy = true 
}

resource "aws_s3_bucket_website_configuration" "portfolio_website" {
  bucket = aws_s3_bucket.portfolio_bucket.id
  index_document { suffix = "index.html" }
  error_document { key    = "index.html" }
}

resource "aws_s3_bucket_public_access_block" "pab" {
  bucket = aws_s3_bucket.portfolio_bucket.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# --- SECURITY & ACCESS ---
resource "aws_cloudfront_origin_access_identity" "oai" {
  comment = "OAI for ${var.project_name}"
}

resource "aws_s3_bucket_policy" "allow_cloudfront" {
  bucket = aws_s3_bucket.portfolio_bucket.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "AllowCloudFrontOAI"
      Effect    = "Allow"
      Principal = { AWS = aws_cloudfront_origin_access_identity.oai.iam_arn }
      Action    = "s3:GetObject"
      Resource  = "${aws_s3_bucket.portfolio_bucket.arn}/*"
    }]
  })
}

# --- CLOUDFRONT DISTRIBUTION ---
resource "aws_cloudfront_distribution" "portfolio_distribution" {
  enabled             = true
  is_ipv6_enabled     = true
  default_root_object = "index.html"
  price_class         = "PriceClass_100"

  # Add alias for your domain
  aliases = var.domain_name != "" ? [var.domain_name, "www.${var.domain_name}"] : []

  origin {
    domain_name = aws_s3_bucket.portfolio_bucket.bucket_regional_domain_name
    origin_id   = "S3-Portfolio"
    s3_origin_config {
      origin_access_identity = aws_cloudfront_origin_access_identity.oai.cloudfront_access_identity_path
    }
  }

  default_cache_behavior {
    allowed_methods  = ["GET", "HEAD", "OPTIONS"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = "S3-Portfolio"
    viewer_protocol_policy = "redirect-to-https"

    forwarded_values {
      query_string = false
      cookies { forward = "none" }
    }
  }

  # SPA Routing Support
  custom_error_response {
    error_code         = 404
    response_code      = 200
    response_page_path = "/index.html"
  }

  restrictions {
    geo_restriction { restriction_type = "none" }
  }

  viewer_certificate {
    acm_certificate_arn      = var.domain_name != "" ? aws_acm_certificate_validation.cert_validation[0].certificate_arn : null
    ssl_support_method       = var.domain_name != "" ? "sni-only" : null
    minimum_protocol_version = var.domain_name != "" ? "TLSv1.2_2021" : null
    cloudfront_default_certificate = var.domain_name == "" ? true : null
  }
}

# # --- ROUTE 53 & DOMAIN CONFIGURATION ---
# # Hosted zone Route 53
# resource "aws_route53_zone" "main" {
#   count = var.domain_name != "" && var.create_route53_zone ? 1 : 0
#   name  = var.domain_name
# }

# # SSL/TLS Certificate with ACM (must be in us-east-1 for CloudFront)
# resource "aws_acm_certificate" "cert" {
#   count           = var.domain_name != "" ? 1 : 0
#   provider        = aws.us_east_1
#   domain_name     = var.domain_name
#   subject_alternative_names = ["www.${var.domain_name}"]
#   validation_method = "DNS"

#   lifecycle {
#     create_before_destroy = true
#   }
# }

# # Validation of the certificate via DNS
# # Validation of the certificate via DNS (Corrected version with for_each)
# resource "aws_route53_record" "cert_validation" {
#   for_each = {
#     for dvo in (var.domain_name != "" ? aws_acm_certificate.cert[0].domain_validation_options : []) : dvo.domain_name => {
#       name   = dvo.resource_record_name
#       record = dvo.resource_record_value
#       type   = dvo.resource_record_type
#     }
#   }

#   allow_overwrite = true
#   name            = each.value.name
#   records         = [each.value.record]
#   ttl             = 60
#   type            = each.value.type
#   zone_id         = var.create_route53_zone ? aws_route53_zone.main[0].zone_id : data.aws_route53_zone.existing[0].zone_id
# }

# resource "aws_acm_certificate_validation" "cert_validation" {
#   count           = var.domain_name != "" ? 1 : 0
#   provider        = aws.us_east_1
#   certificate_arn = aws_acm_certificate.cert[0].arn
#   validation_record_fqdns = [for record in aws_route53_record.cert_validation : record.fqdn]
# }

# # Enregistrements DNS pour pointer vers CloudFront
# resource "aws_route53_record" "root" {
#   count   = var.domain_name != "" ? 1 : 0
#   zone_id = var.create_route53_zone ? aws_route53_zone.main[0].zone_id : data.aws_route53_zone.existing[0].zone_id
#   name    = var.domain_name
#   type    = "A"

#   alias {
#     name                   = aws_cloudfront_distribution.portfolio_distribution.domain_name
#     zone_id                = aws_cloudfront_distribution.portfolio_distribution.hosted_zone_id
#     evaluate_target_health = false
#   }
# }

# resource "aws_route53_record" "www" {
#   count   = var.domain_name != "" ? 1 : 0
#   zone_id = var.create_route53_zone ? aws_route53_zone.main[0].zone_id : data.aws_route53_zone.existing[0].zone_id
#   name    = "www.${var.domain_name}"
#   type    = "A"

#   alias {
#     name                   = aws_cloudfront_distribution.portfolio_distribution.domain_name
#     zone_id                = aws_cloudfront_distribution.portfolio_distribution.hosted_zone_id
#     evaluate_target_health = false
#   }
# }

# # Data source for an existing zone (if create_route53_zone = false)
# data "aws_route53_zone" "existing" {
#   count = var.domain_name != "" && !var.create_route53_zone ? 1 : 0
#   name  = var.domain_name
# }