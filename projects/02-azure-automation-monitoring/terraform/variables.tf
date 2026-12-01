
variable "subscription_id" {
  description = "Azure subscription used for the deployment."
  type        = string
  sensitive   = true
}

variable "location" {
  description = "Azure region for the infrastructure."
  type        = string
  default     = "swedencentral"
}

variable "project_name" {
  description = "Name used to identify project resources."
  type        = string
  default     = "portfolio-monitoring"
}

variable "environment" {
  description = "Deployment environment."
  type        = string
  default     = "lab"
}

variable "monthly_budget_gbp" {
  description = "Monthly budget reference in GBP. Does not enforce a spending limit."
  type        = number
  default     = 10
}
