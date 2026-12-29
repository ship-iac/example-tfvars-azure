variable "env" {
  description = "Environment name, set by .github/shipmate-config.yml."
  type        = string
}

variable "subscription_id" {
  description = "Azure subscription id, set by .github/shipmate-config.yml. Sensitive, so a plan does not show it."
  type        = string
  sensitive   = true
}
