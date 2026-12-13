variable "cluster_name" {
  type    = string
  default = "notes"
}
variable "node_image" {
  type    = string
  default = null
}
variable "kubeconfig_path" {
  type    = string
  default = "~/.kube/notes-config"
}
variable "worker_count" {
  type    = number
  default = 1
}
variable "monitoring_enabled" {
  type    = bool
  default = true
}
variable "kps_chart_version" {
  type        = string
  description = "Pinned kube-prometheus-stack chart version"
}
variable "loki_stack_chart_version" {
  type        = string
  description = "Pinned loki-stack chart version"
}