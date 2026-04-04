# Portfolio Website - Terraform AWS

Portfolio Website – Erwin Pazos

Modern personal portfolio with a complete AWS infrastructure (IaC with Terraform) and CI/CD via GitHub Actions.

[![Live Demo](https://img.shields.io/badge/Live-Demo-blue?style=for-the-badge)](https://erwinpazos.com)
[![React](https://img.shields.io/badge/React-18.3-61DAFB?style=for-the-badge&logo=react)](https://reactjs.org/)
[![TypeScript](https://img.shields.io/badge/TypeScript-5.0-3178C6?style=for-the-badge&logo=typescript)](https://www.typescriptlang.org/)
[![AWS](https://img.shields.io/badge/AWS-Infrastructure-FF9900?style=for-the-badge&logo=amazon-aws)](https://aws.amazon.com/)

## Features

- Modern and responsive design
- Optimized performance (Vite + React)
- Secure infrastructure (HTTPS, private S3)
- Global CDN (CloudFront)
- Infrastructure as Code (Terraform)
- Automated CI/CD with GitHub Actions & OIDC
- SEO optimized
- Hosting under €2/month

## Tech Stack

Frontend: React 18, TypeScript, Vite, React Router, Tailwind CSS  
Infrastructure: AWS (S3, CloudFront), Terraform  
DevOps: AWS CLI, Bash Scripts, GitHub Actions

## Architecture

```
GitHub Actions (OIDC) -> Terraform -> S3 + CloudFront
```

- React app served via CloudFront (private S3 origin)
- SSL via ACM, DNS via Route 53
- No hardcoded credentials - GitHub Actions authenticates via OIDC
- All resource names derived from project name + AWS account ID - nothing hardcoded



## Local Development

```bash
npm install
npm run dev
```



## First-Time AWS Setup

Run once with temporary admin credentials. After this, everything is managed by GitHub Actions automatically on every push.

### Prerequisites

- [AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html)
- [Terraform >= 1.0](https://developer.hashicorp.com/terraform/install)
- AWS account with a temporary admin IAM user

### 1. Create a temporary admin IAM user

In the AWS Console: IAM -> Users -> Create user -> attach `AdministratorAccess` policy -> create access key.

### 2. Configure AWS CLI

```bash
aws configure
# Access Key ID:     <key from above>
# Secret Access Key: <secret from above>
# Region:            eu-west-3
# Output format:     json

# Verify
aws sts get-caller-identity
```

### 3. Configure your variables

Edit `terraform/variables.tf`:
```hcl
variable "domain_name"   { default = "yourdomain.com" }
```

Edit `terraform/iam/variables.tf` if your GitHub details differ:
```hcl
variable "github_org"  { default = "your-github-username" }
variable "github_repo" { default = "portfolio_website_terraform_aws" }
```

### 4. Run the IAM bootstrap

First create the Terraform state bucket, lock table, and GitHub OIDC provider - these must exist before Terraform can run:
**Windows (PowerShell):**
```powershell
$ACCOUNT_ID = $(aws sts get-caller-identity --query Account --output text)
$REGION = "eu-west-3"
$PROJECT = "my-portfolio"
$DOMAIN = "yourdomain.com"

# State bucket
aws s3api create-bucket --bucket "${PROJECT}-tfstate-${ACCOUNT_ID}" --region $REGION --create-bucket-configuration LocationConstraint=$REGION
aws s3api put-bucket-versioning --bucket "${PROJECT}-tfstate-${ACCOUNT_ID}" --versioning-configuration Status=Enabled
aws s3api put-public-access-block --bucket "${PROJECT}-tfstate-${ACCOUNT_ID}" --public-access-block-configuration "BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true"

# DynamoDB lock table
aws dynamodb create-table --table-name "${PROJECT}-tflocks-${ACCOUNT_ID}" --region $REGION --attribute-definitions AttributeName=LockID,AttributeType=S --key-schema AttributeName=LockID,KeyType=HASH --billing-mode PAY_PER_REQUEST

# GitHub OIDC provider
aws iam create-open-id-connect-provider --url https://token.actions.githubusercontent.com --client-id-list sts.amazonaws.com --thumbprint-list 6938fd4d98bab03faadb97b34396831e3780aea1 1c58a3a8518e8759bf075b76b750d4f2df264fcd

# Route 53 Hosted Zone (only needed once per domain, do NOT run if you already have it)
aws route53 create-hosted-zone --name $DOMAIN --caller-reference $(Get-Date -UFormat %s)

# If needed to be created either add the records SOA and NS to whom manage your domain to let aws manage the domain, or don't do it if you use other service like cloudflare as intermediate.
```

**Linux/macOS:**
```bash
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
REGION="eu-west-3"
PROJECT="my-portfolio"
DOMAIN="yourdomain.com"

# State bucket
aws s3api create-bucket --bucket "${PROJECT}-tfstate-${ACCOUNT_ID}" --region ${REGION} --create-bucket-configuration LocationConstraint=${REGION}
aws s3api put-bucket-versioning --bucket "${PROJECT}-tfstate-${ACCOUNT_ID}" --versioning-configuration Status=Enabled
aws s3api put-public-access-block --bucket "${PROJECT}-tfstate-${ACCOUNT_ID}" --public-access-block-configuration "BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true"

# DynamoDB lock table
aws dynamodb create-table --table-name "${PROJECT}-tflocks-${ACCOUNT_ID}" --region ${REGION} --attribute-definitions AttributeName=LockID,AttributeType=S --key-schema AttributeName=LockID,KeyType=HASH --billing-mode PAY_PER_REQUEST

# GitHub OIDC provider
aws iam create-open-id-connect-provider \
  --url https://token.actions.githubusercontent.com \
  --client-id-list sts.amazonaws.com \
  --thumbprint-list 6938fd4d98bab03faadb97b34396831e3780aea1 1c58a3a8518e8759bf075b76b750d4f2df264fcd

# Route 53 Hosted Zone (only needed once per domain, do NOT run if you already have it)
aws route53 create-hosted-zone --name "${DOMAIN}" --caller-reference $(date +%s)

# If needed to be created either add the records SOA and NS to whom manage your domain to let aws manage the domain, or don't do it if you use other service like cloudflare as intermediate.
```

Then apply the IAM role via Terraform. This imports the resources created above into state and creates the least-privilege OIDC IAM role with all policies needed by GitHub Actions (S3, CloudFront, Route53, ACM, DynamoDB):
```bash
cd terraform/iam
terraform init
terraform apply
```

Copy the `github_actions_role_arn` from the output.

### 5. Add GitHub Secret

Repository -> Settings -> Secrets and variables -> Actions -> New secret:
- Name: `AWS_PORTFOLIO_ARN`
- Value: `<role ARN from output>`

### 6. Deploy

```bash
git add .
git commit -m "initial deploy"
git push origin main
```

GitHub Actions will provision all infrastructure and deploy the site. Monitor progress in the Actions tab.



## Custom Domain Managed outside AWS Route 53

During first deployment, if your domain is managed externally (e.g., Cloudflare):

1. AWS Console -> Route 53 -> Hosted Zones -> your domain -> copy the CNAMEs added to the zone
2. Add them to your domain manager
3. Cloudfront validation should be done quickly, otherwise re-run the workflow if needed

After the deployement is complete, Route 53 create Aliases for the entry point as A records:
- Add them in your domain manager as CNAME


## Contact Form 

*(Note: The contact form components are solely documented here as a reference and are not included in the repository's codebase).*

If you wish to implement a serverless contact form on AWS, you can extend this architecture by adding the following components:

1. **AWS Lambda**: A Python/Node.js function to handle the form payload.
2. **Amazon API Gateway**: To expose a secure HTTP endpoint for your React frontend to submit the form data.
3. **Amazon SES (Simple Email Service)**: Used by the Lambda function to dispatch the email to your address.
   - *Requires verification of sender/receiver emails.*
   - *For production traffic you'll need to request SES production access to remove the sandbox restriction.*



## Infrastructure

| Resource | Purpose |
|---|---|
| S3 | Private website hosting |
| CloudFront | Global CDN + HTTPS |
| Route 53 | DNS + SSL validation |
| ACM | SSL certificate |



## Project Structure

```
portfolio_website_terraform_aws/
├── terraform/
│   ├── iam/            # One-time bootstrap: state bucket, lock table, OIDC role
│   ├── main.tf         # Website infrastructure (S3, CloudFront, Route53, ACM)
│   └── variables.tf    # Configuration
├── src/                # React application
└── .github/workflows/deploy.yml  # CI/CD pipeline
```



## Cleanup

```bash
# Destroy website infrastructure
cd terraform
terraform init -backend-config=backend.tfvars
terraform destroy

# Destroy IAM role and policies
cd terraform/iam
terraform destroy
# Note: state bucket has prevent_destroy = true, delete manually if needed
```



## Cost

~$1-2/month (S3 + CloudFront + Route 53).



## Author

Erwin Pazos  
[LinkedIn](https://linkedin.com/in/erwin-pazos/) | [GitHub](https://github.com/erwinpazos)