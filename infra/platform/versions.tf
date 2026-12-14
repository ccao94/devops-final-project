terraform {
  required_version = ">= 1.6"

  backend "local" {
    path = "../../shared-state/platform.tfstate"
  }
  required_providers {
    kind = {
      source  = "tehcyx/kind"
      version = "~> 0.6"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.17"
    }
  }
}