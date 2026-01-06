variable "aws_region" {
  description = "The AWS region to deploy resources"
  type        = string
  default     = "eu-west-3"
}

variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "your-name-portfolio-website-bucket"
}

variable "bucket_name" {
  description = "The name of the S3 bucket for the website"
  type        = string
  default     = "your-name-portfolio-website-bucket"
}

variable "domain_name" {
  description = "The domain name for the website (e.g., example.com)"
  type        = string
  default     = ""
}

variable "create_route53_zone" {
  description = "Whether to create a new Route 53 hosted zone"
  type        = bool
  default     = true
}