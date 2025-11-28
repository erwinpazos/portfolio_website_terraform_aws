# terraform/variables.tf

variable "aws_region" {
  description = "AWS region to deploy the infrastructure"
  type        = string
  default     = "eu-west-3"  # Paris
}

variable "bucket_name" {
  description = "Unique S3 bucket name (must be globally unique)"
  type        = string
  # Example: "my-portfolio-2024-username"
}

variable "domain_name" {
  description = "Custom domain name (optional)"
  type        = string
  default     = ""
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "production"
}