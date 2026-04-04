variable "aws_region" {
  description = "The AWS region to deploy resources"
  type        = string
  default     = "eu-west-3"
}

variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "my-portfolio"
}

variable "bucket_name" {
  description = "The name of the S3 bucket for the website (leave empty to auto-generate with account ID suffix)"
  type        = string
  default     = ""
}

variable "domain_name" {
  description = "The domain name for the website (e.g., example.com) (leave empty if none)"
  type        = string
  default     = ""
}
