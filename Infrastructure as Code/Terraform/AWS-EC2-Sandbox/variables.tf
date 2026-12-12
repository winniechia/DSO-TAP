variable "expected_account_id" {
  description = "Expected AWS account ID for the sandbox"
  type        = string
  sensitive   = true

  validation {
    condition     = can(regex("^[0-9]{12}$", var.expected_account_id))
    error_message = "The AWS account ID must contain exactly 12 digits."
  }
}
