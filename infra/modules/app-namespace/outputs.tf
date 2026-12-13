output "namespace" {
  value = kubernetes_namespace.this.metadata[0].name
}

output "db_secret_name" {
  value = kubernetes_secret.db.metadata[0].name
}
