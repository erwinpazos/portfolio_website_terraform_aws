variable "region" {
  description = "AWS Region"
  type        = string
  default     = "eu-west-3"
}

variable "project_name" {
  description = "Prefix for resources"
  type        = string
  default     = "my-portfolio"
}

variable "github_org" {
  description = "GitHub Organization or Username"
  type        = string
  default     = "your-github-username"
}

variable "github_repo" {
  description = "GitHub Repository Name"
  type        = string
  default     = "portfolio_website_terraform_aws"
}

variable "github_branch" {
  description = "GitHub branch to allow deployments from"
  type        = string
  default     = "main"
}
