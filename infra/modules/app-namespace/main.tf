terraform {
  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.33"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

resource "kubernetes_namespace" "this" {
  metadata {
    name   = var.name
    labels = merge({ env = var.name, owner = var.owner }, var.extra_labels)
  }
}

resource "random_password" "db" {
  length  = 24
  special = false
}

resource "kubernetes_secret" "db" {
  metadata {
    name      = "notes-db"
    namespace = kubernetes_namespace.this.metadata[0].name
  }

  data = {
    DB_USER           = "notes"
    DB_PASSWORD       = random_password.db.result
    POSTGRES_DB       = "notes"
    POSTGRES_USER     = "notes"
    POSTGRES_PASSWORD = random_password.db.result
  }
}
