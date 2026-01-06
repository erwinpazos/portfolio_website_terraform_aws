
Portfolio Website – Erwin Pazos

Modern personal portfolio with a complete AWS infrastructure (IaC with Terraform) and CI/CD via GitHub Actions.

Software & AI Engineering Student | Cloud Development Engineer

[![Live Demo](https://img.shields.io/badge/Live-Demo-blue?style=for-the-badge)](https://erwinpazos.com)
[![Built with React](https://img.shields.io/badge/React-18.3-61DAFB?style=for-the-badge&logo=react)](https://reactjs.org/)
[![TypeScript](https://img.shields.io/badge/TypeScript-5.0-3178C6?style=for-the-badge&logo=typescript)](https://www.typescriptlang.org/)
[![AWS](https://img.shields.io/badge/AWS-Infrastructure-FF9900?style=for-the-badge&logo=amazon-aws)](https://aws.amazon.com/)

---

## Features

- Modern and responsive design
- Optimized performance (Vite + React)
- Secure infrastructure (HTTPS, private S3)
- Global CDN (CloudFront)
- Infrastructure as Code (Terraform)
- Automated CI/CD with GitHub Actions & OIDC
- SEO optimized
- Hosting under €3/month

---

## Tech Stack

Frontend: React 18, TypeScript, Vite, React Router, Tailwind CSS  
Infrastructure: AWS (S3, CloudFront), Terraform  
DevOps: AWS CLI, Bash Scripts, GitHub Actions

---

## Quick Start

```bash
# Install dependencies
npm install

# Start development server
npm run dev

# Build for production
npm run build

# Preview production build
npm run preview
```

---
## Automated Deployment

This project uses **Continuous Deployment (CD)**. You don't need to manually upload files or run Terraform from your local machine.

### How it works:
1. **Push to `main`**: Any commit pushed to the `main` branch triggers the GitHub Actions workflow.
2. **Automated Build**: GitHub installs dependencies and builds the production-ready React app.
3. **Infrastructure Check**: Terraform automatically ensures the AWS infrastructure (S3, CloudFront) is up-to-date.
4. **Cloud Sync**: The build artifacts are synced to S3, and the CloudFront cache is invalidated to serve the latest version globally.

### 🔗 Accessing your site
Once the deployment is finished, you can find your public URL:
- In the **GitHub Actions** logs, under the **Terraform Init & Apply** step (look for the `website_url` output).
- Or by checking your **CloudFront Distributions** in the AWS Console.

*Monitoring: You can track the deployment progress in the **Actions** tab of this repository.*

## Project Structure

```
portfolio/
├── src/              # React source code
├── terraform/        # AWS Infrastructure as Code
└── ...
```

---

## AWS CI/CD & Infrastructure Setup

### 1. GitHub OIDC Provider for AWS

1. Go to IAM > Identity providers > Add provider
2. Select OpenID Connect
3. Provider URL: `https://token.actions.githubusercontent.com`
4. Audience: `sts.amazonaws.com`
5. Create provider


### 2. Create S3 Bucket for Terraform State (Manual Step)

You must manually create a unique S3 bucket for Terraform state (e.g., your-unique-terraform-state-bucket).

**Region Warning:** The bucket must be created in the same region as defined in your `terraform/main.tf` (default: eu-west-3).

Enable bucket versioning for this bucket.

The website hosting S3 bucket will be created automatically by Terraform.

Replace all S3 bucket names in the IAM policies below with your chosen unique names.

### 3. IAM Policies

Create the following policies (replace bucket names with your unique names):

#### S3 Policy
**Name:** `portfolio-website-S3-policy`  
**Description:** Grants access to the portfolio website S3 buckets (replace bucket names with your unique values)
```json
{
	"Version": "2012-10-17",
	"Statement": [
		{
			"Effect": "Allow",
			"Action": [
				"s3:Get*",
				"s3:List*",
				"s3:CreateBucket",
				"s3:DeleteBucket",
				"s3:PutBucketWebsite",
				"s3:PutBucketPolicy",
				"s3:PutBucketPublicAccessBlock"
			],
			"Resource": [
				"arn:aws:s3:::your-name-portfolio-website-bucket",
				"arn:aws:s3:::your-unique-terraform-state-bucket"
			]
		},
		{
			"Effect": "Allow",
			"Action": [
				"s3:PutObject", 
				"s3:GetObject", 
				"s3:DeleteObject"
			],
			"Resource": [
				"arn:aws:s3:::your-name-portfolio-website-bucket/*",
				"arn:aws:s3:::your-unique-terraform-state-bucket/*"
			]
		}
	]
}
```

#### CloudFront Policy
**Name:** `portfolio-website-cloudfront-policy`  
**Description:** Grants access to CloudFront for portfolio website management via Terraform
```json
{
	"Version": "2012-10-17",
	"Statement": [
		{
			"Effect": "Allow",
			"Action": [
				"cloudfront:GetDistribution",
				"cloudfront:CreateDistribution",
				"cloudfront:UpdateDistribution",
				"cloudfront:ListDistributions",
				"cloudfront:CreateInvalidation",
				"cloudfront:TagResource",
				"cloudfront:ListTagsForResource"
			],
			"Resource": "*" 
		}
	]
}
```

#### CloudFront Security & Identity Policy
**Name:** `portfolio-website-infra-policy`  
**Description:** Grants permissions to manage CloudFront security identities (OAI/OAC) and automated service roles. This enables secure, private communication between CloudFront and S3 without public bucket access.
```json
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "CloudFrontInfrastructureManagement",
            "Effect": "Allow",
            "Action": [
                "cloudfront:CreateOriginAccessControl",
                "cloudfront:GetOriginAccessControl",
                "cloudfront:DeleteOriginAccessControl",
                "cloudfront:UpdateOriginAccessControl",
                "cloudfront:CreateCloudFrontOriginAccessIdentity",
                "cloudfront:GetCloudFrontOriginAccessIdentity"
            ],
            "Resource": "*"
        },
        {
            "Sid": "AllowCloudFrontServiceLinkedRole",
            "Effect": "Allow",
            "Action": "iam:CreateServiceLinkedRole",
            "Resource": "arn:aws:iam::*:role/aws-service-role/cloudfront.amazonaws.com/AWSServiceRoleForCloudFront",
            "Condition": {
                "StringLike": {
                    "iam:AWSServiceName": "cloudfront.amazonaws.com"
                }
            }
        }
    ]
}
```

---

### 4. Create IAM Role for GitHub Actions

1. Go to IAM > Roles > Create Role
2. Select Web identity
3. Choose the OIDC provider and audience as above
4. Specify your GitHub org/repo/branch
5. Attach the three policies above
6. Name: portfolio-website-github-oidc-role

---

### 5. Configure Terraform & Variables

- In `main.tf` and `variables.tf`, update bucket names and region as needed

---

### 6. GitHub Secrets

In your repository: Settings > Secrets and variables > Actions

- Create a new secret: `AWS_PORTFOLIO_ARN` with the ARN of the IAM role above

---

Now your portfolio is ready for production but with cloudfront random domain. See next steps to add your own domain if you pocess one.

### New IAM policies

#### Route 53 Policy
**Name:** `portfolio-website-route53-policy`  
**Description:** Grants access to Route 53 for domain management
```json
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "Route53Management",
            "Effect": "Allow",
            "Action": [
                "route53:GetHostedZone",
                "route53:CreateHostedZone",
                "route53:DeleteHostedZone",
                "route53:ListHostedZones",
                "route53:ListHostedZonesByName",
                "route53:ChangeResourceRecordSets",
                "route53:ListResourceRecordSets",
                "route53:GetChange",
                "route53:ListTagsForResource"
            ],
            "Resource": "*"
        }
    ]
}
```

#### ACM Certificate Policy

**Name:** `portfolio-website-acm-policy`  
**Description:** Grants access to ACM for SSL certificate management
```json
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "ACMManagement",
            "Effect": "Allow",
            "Action": [
                "acm:RequestCertificate",
                "acm:DescribeCertificate",
                "acm:ListCertificates",
                "acm:DeleteCertificate",
                "acm:GetCertificate",
                "acm:ListTagsForCertificate"
            ],
            "Resource": "arn:aws:acm:us-east-1:*:certificate/*"
        }
    ]
}
```
---
Add those two policies to your portfolio-website-github-oidc-role IAM role.

### Configure Your Custom Domain

1. **Update Terraform Configuration**
   - Open `terraform/variables.tf`
   - Set your domain name in the `domain_name` variable
   - Open `terraform/main.tf`
   - Uncomment the AWS Certificate Manager (ACM) configuration section at the end of the file

2. **Deploy Changes**
   - Push your changes to GitHub to trigger the CI/CD pipeline

### First Deployment with Custom Domain

When Terraform runs for the first time, it will create a Route 53 hosted zone for your domain. You must then configure your domain registrar to use AWS name servers:

1. **Get AWS Name Servers**
   - Go to AWS Console → Route 53 → Hosted Zones
   - Select your domain's hosted zone
   - Note the 4 name servers (NS records)

2. **Update Your Domain Registrar**
   - Log in to your domain provider (e.g., Cloudflare, Infomaniak, GoDaddy)
   - Navigate to DNS settings/management
   - Replace the existing name servers with the 4 AWS name servers
   - **Important:** Remove the trailing dot (.) from each name server when entering them

3. **Wait for DNS Propagation & Certificate Validation**
   - GitHub Actions will complete successfully once the SSL certificate is validated (~10 minutes)
   - DNS propagation may take longer (up to 48 hours in some cases)
   - If the workflow fails, wait a bit and re-run the job — the certificate should validate quickly once DNS propagates

---

Once complete, your portfolio will be accessible via HTTPS at your custom domain.

## Author

Erwin Pazos  
Telecom Physique Strasbourg  
Strasbourg, France  
[LinkedIn](https://linkedin.com/in/erwin-pazos/) | [GitHub](https://github.com/erwinpazos)

---

Built with React, TypeScript, Terraform, and AWS
