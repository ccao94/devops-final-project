terraform {
  required_version = ">= 1.6"

  backend "local" {
    path = "../../../shared-state/staging.tfstate"
  }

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
