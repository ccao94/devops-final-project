variable "pr_number" {
  type        = string
  description = "Pull request number"
}

variable "expires" {
  type        = string
  description = "Expiry date YYYY-MM-DD"

  validation {
    condition     = can(regex("^[0-9]{4}-[0-9]{2}-[0-9]{2}$", var.expires))
    error_message = "expires must be a date like AAAA-MM-DD."
  }
}

variable "owner" {
  type    = string
  default = "team-notes"
}

variable "kubeconfig_path" {
  type    = string
  default = "~/.kube/notes-config"
}

variable "kube_context" {
  type    = string
  default = "kind-notes"
}
