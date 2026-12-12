data "aws_caller_identity" "current" {}

resource "terraform_data" "sandbox_guard" {
  lifecycle {
    precondition {
      condition = can(regex(
        "^arn:aws:sts::[0-9]{12}:assumed-role/DSO-TAP-Sandbox-Role/",
        data.aws_caller_identity.current.arn
      ))
      error_message = "Safety check failed: Terraform must use DSO-TAP-Sandbox-Role."
    }
  }
}
