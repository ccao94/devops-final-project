variable "name" {
  type        = string
  description = "Namespace name"
}

variable "owner" {
  type    = string
  default = "team-notes"
}

variable "extra_labels" {
  type    = map(string)
  default = {}
}
