variable "cluster_name" {
  type        = string
  description = "Name of the kind cluster"
}

variable "node_image" {
  type        = string
  default     = null
  description = "kindest/node image, null = provider default"
}

variable "kubeconfig_path" {
  type        = string
  default     = "~/.kube/notes-config"
  description = "Where the kubeconfig is written"
}

variable "worker_count" {
  type    = number
  default = 1
}