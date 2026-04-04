terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
  # Local state â€” this root runs once with admin credentials
  # State file is kept locally, not in S3
}

provider "aws" {
  region = var.region
}

data "aws_caller_identity" "current" {}

locals {
  account_id     = data.aws_caller_identity.current.account_id
  state_bucket   = "${var.project_name}-tfstate-${local.account_id}"
  lock_table     = "${var.project_name}-tflocks-${local.account_id}"
  role_name      = "${var.project_name}-github-actions"
  website_bucket = "${var.project_name}-bucket-${local.account_id}"
}

# --- STATE BUCKET ---
import {
  to = aws_s3_bucket.state
  id = local.state_bucket
}

resource "aws_s3_bucket" "state" {
  bucket = local.state_bucket
  lifecycle { prevent_destroy = true }
}

resource "aws_s3_bucket_versioning" "state" {
  bucket = aws_s3_bucket.state.id
  versioning_configuration { status = "Enabled" }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "state" {
  bucket = aws_s3_bucket.state.id
  rule {
    apply_server_side_encryption_by_default { sse_algorithm = "AES256" }
  }
}

resource "aws_s3_bucket_public_access_block" "state" {
  bucket                  = aws_s3_bucket.state.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# --- DYNAMODB LOCK TABLE ---
import {
  to = aws_dynamodb_table.locks
  id = local.lock_table
}

resource "aws_dynamodb_table" "locks" {
  name         = local.lock_table
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "LockID"
  attribute {
    name = "LockID"
    type = "S"
  }
}

# --- GITHUB OIDC PROVIDER ---
import {
  to = aws_iam_openid_connect_provider.github
  id = "arn:aws:iam::${local.account_id}:oidc-provider/token.actions.githubusercontent.com"
}

resource "aws_iam_openid_connect_provider" "github" {
  url             = "https://token.actions.githubusercontent.com"
  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = [
    "6938fd4d98bab03faadb97b34396831e3780aea1",
    "1c58a3a8518e8759bf075b76b750d4f2df264fcd"
  ]
}

# --- GITHUB ACTIONS IAM ROLE ---
resource "aws_iam_role" "github_actions" {
  name = local.role_name
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Federated = aws_iam_openid_connect_provider.github.arn }
      Action    = "sts:AssumeRoleWithWebIdentity"
      Condition = {
        StringEquals = { "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com" }
        StringLike   = { "token.actions.githubusercontent.com:sub" = "repo:${var.github_org}/${var.github_repo}:ref:refs/heads/${var.github_branch}" }
      }
    }]
  })
}

# --- IAM POLICIES ---

resource "aws_iam_policy" "s3" {
  name        = "${var.project_name}-s3-policy"
  description = "Grants access to S3 buckets for website hosting and Terraform state"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "BucketActions"
        Effect = "Allow"
        Action = ["s3:Get*", "s3:List*", "s3:CreateBucket", "s3:DeleteBucket",
          "s3:PutBucketWebsite", "s3:PutBucketPolicy", "s3:DeleteBucketPolicy",
          "s3:PutBucketPublicAccessBlock", "s3:PutBucketTagging"]
        Resource = [
          "arn:aws:s3:::${local.website_bucket}",
          "arn:aws:s3:::${local.state_bucket}"
        ]
      },
      {
        Sid    = "ObjectActions"
        Effect = "Allow"
        Action = ["s3:PutObject", "s3:GetObject", "s3:DeleteObject", "s3:PutObjectAcl"]
        Resource = [
          "arn:aws:s3:::${local.website_bucket}/*",
          "arn:aws:s3:::${local.state_bucket}/*"
        ]
      }
    ]
  })
}

resource "aws_iam_policy" "cloudfront" {
  name        = "${var.project_name}-cloudfront-policy"
  description = "Grants access to CloudFront for CDN management"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "DistributionManagement"
        Effect = "Allow"
        Action = ["cloudfront:GetDistribution", "cloudfront:GetDistributionConfig",
          "cloudfront:CreateDistribution", "cloudfront:UpdateDistribution",
          "cloudfront:DeleteDistribution", "cloudfront:CreateInvalidation",
          "cloudfront:GetInvalidation", "cloudfront:ListInvalidations",
          "cloudfront:TagResource", "cloudfront:UntagResource", "cloudfront:ListTagsForResource",
          "cloudfront:CreateCloudFrontOriginAccessIdentity", "cloudfront:GetCloudFrontOriginAccessIdentity",
          "cloudfront:DeleteCloudFrontOriginAccessIdentity", "cloudfront:UpdateCloudFrontOriginAccessIdentity",
          "cloudfront:ListDistributions", "cloudfront:ListCloudFrontOriginAccessIdentities"]
        Resource = "*"
      },
      {
        Sid    = "ServiceLinkedRole"
        Effect = "Allow"
        Action = "iam:CreateServiceLinkedRole"
        Resource = "arn:aws:iam::${local.account_id}:role/aws-service-role/cloudfront.amazonaws.com/AWSServiceRoleForCloudFront"
        Condition = { StringLike = { "iam:AWSServiceName" = "cloudfront.amazonaws.com" } }
      }
    ]
  })
}

resource "aws_iam_policy" "route53" {
  name        = "${var.project_name}-route53-policy"
  description = "Grants access to Route 53 for DNS management"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "ZoneManagement"
        Effect = "Allow"
        Action = ["route53:GetHostedZone", "route53:CreateHostedZone", "route53:DeleteHostedZone",
          "route53:ListHostedZones", "route53:ListHostedZonesByName", "route53:GetHostedZoneCount",
          "route53:ListTagsForResource", "route53:ChangeTagsForResource"]
        Resource = "*"
      },
      {
        Sid    = "RecordManagement"
        Effect = "Allow"
        Action = ["route53:ChangeResourceRecordSets", "route53:ListResourceRecordSets", "route53:GetChange"]
        Resource = ["arn:aws:route53:::hostedzone/*", "arn:aws:route53:::change/*"]
      }
    ]
  })
}

resource "aws_iam_policy" "acm" {
  name        = "${var.project_name}-acm-policy"
  description = "Grants access to ACM for SSL certificate management"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "CertificateManagement"
        Effect = "Allow"
        Action = ["acm:RequestCertificate", "acm:DescribeCertificate", "acm:DeleteCertificate",
          "acm:GetCertificate", "acm:ListTagsForCertificate", "acm:AddTagsToCertificate",
          "acm:RemoveTagsFromCertificate"]
        Resource = "arn:aws:acm:*:${local.account_id}:certificate/*"
      },
      {
        Sid      = "ListCertificates"
        Effect   = "Allow"
        Action   = ["acm:ListCertificates"]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_policy" "dynamodb" {
  name        = "${var.project_name}-dynamodb-policy"
  description = "Grants access to DynamoDB for Terraform state locking"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid    = "StateLocking"
      Effect = "Allow"
      Action = ["dynamodb:GetItem", "dynamodb:PutItem", "dynamodb:DeleteItem", "dynamodb:DescribeTable"]
      Resource = "arn:aws:dynamodb:${var.region}:${local.account_id}:table/${local.lock_table}"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "attachments" {
  for_each = {
    s3         = aws_iam_policy.s3.arn
    cloudfront = aws_iam_policy.cloudfront.arn
    route53    = aws_iam_policy.route53.arn
    acm        = aws_iam_policy.acm.arn
    dynamodb   = aws_iam_policy.dynamodb.arn
  }
  role       = aws_iam_role.github_actions.name
  policy_arn = each.value
}
