terraform {
  required_version = ">=1.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">=5.9"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "3.1.1"
    }
  }
}