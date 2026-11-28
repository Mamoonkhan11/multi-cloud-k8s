terraform {
  required_version = ">= 1.10.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 7.39.0, < 9.0.0"
    }
    google-beta = {
      source  = "hashicorp/google-beta"
      version = ">= 7.39.0, < 9.0.0"
    }
  }
}

provider "google" {
  project        = var.project_id
  region         = var.gcp_region
  default_labels = local.common_labels
}

provider "google-beta" {
  project        = var.project_id
  region         = var.gcp_region
  default_labels = local.common_labels
}
