variable "aws_region" {
  description = "The target AWS Region"
  type        = string
  default     = "ap-southeast-2"
}

variable "environment" {
  description = "Deployment environment name"
  type        = string
  default     = "dev"
}

variable "alert_email" {
  description = "Email address to receive budget threshold and cloud alarm alerts"
  type        = string
  default     = "umanagalla27@gmail.com"
}

variable "budget_limit_usd" {
  description = "Maximum monthly AWS spend limit before triggering alerts"
  type        = string
  default     = "5.0"
}
