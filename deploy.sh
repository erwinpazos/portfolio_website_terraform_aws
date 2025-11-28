#!/bin/bash
# deploy.sh - Script to deploy the website to AWS

set -e  # Stop on error

echo "Deploying portfolio to AWS..."

# 1. Build the website
echo "Building React site..."
npm run build

# 2. Upload to S3
echo "Uploading files to S3..."
BUCKET_NAME=$(terraform -chdir=terraform output -raw s3_bucket_name)
aws s3 sync build/ s3://$BUCKET_NAME --delete

# 3. Invalidate CloudFront cache
echo "Invalidating CloudFront cache..."
DISTRIBUTION_ID=$(terraform -chdir=terraform output -raw cloudfront_distribution_id)
aws cloudfront create-invalidation --distribution-id $DISTRIBUTION_ID --paths "/*"

# 4. Display URL
echo "Deployment completed successfully!"
echo "Your website is available at:"
terraform -chdir=terraform output website_url