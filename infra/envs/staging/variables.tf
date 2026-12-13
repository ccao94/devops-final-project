variable "kubeconfig_path" {
  type    = string
  default = "~/.kube/notes-config"
}

variable "kube_context" {
  type    = string
  default = "kind-notes"
}
