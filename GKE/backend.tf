terraform {
  backend "gcs" {
    bucket = "gke-bucket-20026"
    prefix = "gke-bucket-20026/terraform/terraform-gke.tfstate"
  }
}
