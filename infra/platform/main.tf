module "cluster" {
  source          = "../modules/kind-cluster"
  cluster_name    = var.cluster_name
  node_image      = var.node_image
  kubeconfig_path = var.kubeconfig_path
  worker_count    = var.worker_count
}
provider "helm" {
  repository_config_path = "${path.module}/.helm/repositories.yaml"
  repository_cache       = "${path.module}/.helm/cache"
  kubernetes {
    host                   = module.cluster.endpoint
    client_certificate     = module.cluster.client_certificate
    client_key             = module.cluster.client_key
    cluster_ca_certificate = module.cluster.cluster_ca_certificate
  }
}