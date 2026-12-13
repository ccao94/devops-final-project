output "cluster_name" {
  value = module.cluster.cluster_name
}
output "kubeconfig_path" {
  value = module.cluster.kubeconfig_path
}
output "grafana_port_forward" {
  value = "kubectl -n monitoring port-forward svc/monitoring-grafana 3001:80"
}