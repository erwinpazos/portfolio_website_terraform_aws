# Portfolio Website Deployment on AWS with Terraform

A complete infrastructure-as-code solution for deploying a React portfolio website on AWS using S3, CloudFront, and optional custom domain with Route 53.

## Prerequisites

### 1. Install Required Tools

**Terraform**:
```bash
# Windows (with Chocolatey)
choco install terraform

# Or download from: https://www.terraform.io/downloads
```

**AWS CLI**:
```bash
# Windows
choco install awscli

# Or download from: https://aws.amazon.com/cli/
```

### 2. Configure AWS

1. Create an AWS account (free tier available for first year)
2. Create an IAM user with administrator privileges
3. Get your `Access Key ID` and `Secret Access Key`
4. Configure AWS CLI:

```bash
aws configure
# AWS Access Key ID: [Your key]
# AWS Secret Access Key: [Your secret]
# Default region name: eu-west-3
# Default output format: json
```

## Project Structure

```
Portfolio_Website/
├── build/              # Compiled website (npm run build)
├── src/                # React source code
├── terraform/          # Infrastructure as Code
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   ├── terraform.tfvars
│   └── .gitignore
├── deploy.sh           # Deployment script
└── package.json
```

## Initial Deployment

### Step 1: Prepare Terraform

```bash
# Navigate to terraform directory
cd terraform

# Initialize Terraform (downloads providers)
terraform init
```

### Step 2: Configure Variables

Edit `terraform/terraform.tfvars`:
```hcl
bucket_name = "my-portfolio-unique"  # MUST be globally unique
aws_region  = "eu-west-3"
```

### Step 3: Plan Deployment

```bash
# See what Terraform will create
terraform plan
```

You should see:
- 1 S3 bucket
- 1 CloudFront distribution
- 1 Origin Access Identity
- Policies and configurations

### Step 4: Create Infrastructure

```bash
# Create all AWS resources
terraform apply

# Type 'yes' to confirm
```

**Execution time**: 5-10 minutes (CloudFront is slow to provision)

### Step 5: Deploy Website

```bash
# Return to project root
cd ..

# Make script executable (Linux/Mac)
chmod +x deploy.sh

# Deploy
./deploy.sh
```

Or manually:
```bash
# Build
npm run build

# Upload to S3
aws s3 sync build/ s3://YOUR-BUCKET-NAME --delete

# Invalidate CloudFront cache
aws cloudfront create-invalidation \
  --distribution-id DISTRIBUTION-ID \
  --paths "/*"
```

## Useful Commands

### View Created Resources
```bash
cd terraform
terraform show
```

### Get Website URL
```bash
terraform output website_url
```

### Update Infrastructure
```bash
# After modifying main.tf
terraform plan
terraform apply
```

### Destroy All Infrastructure
```bash
# WARNING: Deletes EVERYTHING
terraform destroy
```

## Development Workflow

1. **Modify code** in `src/`
2. **Test locally**: `npm run dev`
3. **Build**: `npm run build`
4. **Deploy**: `./deploy.sh`
5. **Verify**: Open CloudFront URL

## Estimated Costs

- **S3**: ~$0.50/month (for 10 GB storage + transfer)
- **CloudFront**: ~$1-2/month (for moderate traffic)
- **Route 53**: ~$0.50/month (if custom domain)

**Total**: $2-3/month

**AWS Free Tier**: Free for first year with new account!

## Adding Custom Domain

### 1. Purchase Domain (Namecheap, OVH, AWS Route 53)

### 2. Uncomment in `terraform/main.tf`:
- `aws_acm_certificate` resource
- `aws_route53_zone` resource
- `aws_route53_record` resources
- `aliases` in CloudFront

### 3. Modify `terraform.tfvars`:
```hcl
domain_name = "yourdomain.com"
```

### 4. Apply Changes:
```bash
terraform apply
```

### 5. Validate SSL Certificate
AWS will send an email or you need to create a DNS record for validation.

### 6. Update Bucket
```bash
aws s3 sync build/ s3://website-portfolio-2025-erwin --delete
```

## Troubleshooting

### Error "bucket name already exists"
S3 bucket names must be **globally unique**. Change `bucket_name` in `terraform.tfvars`.

### CloudFront shows 403 error
Wait 10-15 minutes after first deployment (DNS propagation).

### Website doesn't update
Invalidate CloudFront cache:
```bash
aws cloudfront create-invalidation \
  --distribution-id YOUR-DISTRIB-ID \
  --paths "/*"
```

## Security

**Automatically configured**:
- HTTPS enforced
- Private S3 bucket (access via CloudFront only)
- Security headers

**Manual security steps**:
- Never commit `terraform.tfvars` with secrets
- Use AWS Secrets Manager for sensitive credentials
- Enable MFA on your AWS account

## CI/CD with GitHub Actions

See `.github/workflows/deploy.yml` for automated deployment on push to `main`.

## Support

- [Terraform AWS Documentation](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [AWS S3 Static Website](https://docs.aws.amazon.com/AmazonS3/latest/userguide/WebsiteHosting.html)
- [CloudFront Documentation](https://docs.aws.amazon.com/cloudfront/)

## License

MIT License - see LICENSE file for details.

---

**Built with Infrastructure as Code**