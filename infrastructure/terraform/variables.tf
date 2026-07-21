variable "environment" {
  description = "Non-production validation environment."
  type        = string
  default     = "local"

  validation {
    condition     = contains(["local", "test"], var.environment)
    error_message = "CODEX-000 Terraform accepts only local or test."
  }
}
