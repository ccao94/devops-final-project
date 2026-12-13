provider "kubernetes" {
  config_path    = pathexpand(var.kubeconfig_path)
  config_context = var.kube_context
}

module "ns" {
  source = "../../modules/app-namespace"
  name   = "staging"
}
