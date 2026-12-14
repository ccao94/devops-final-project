provider "kubernetes" {
  config_path    = pathexpand(var.kubeconfig_path)
  config_context = var.kube_context
}

module "ns" {
  source = "../modules/app-namespace"
  name   = "pr-${var.pr_number}"
  owner  = var.owner

  extra_labels = {
    purpose = "preview"
    pr      = var.pr_number
    expires = var.expires
  }
}
