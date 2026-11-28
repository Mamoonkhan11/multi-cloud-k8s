terraform {
  backend "gcs" {
    bucket = "gke-bucket-20026"
    # Note: In GCS backend, "prefix" is a folder prefix; Terraform appends "/default.tfstate".
    # Keep unchanged once state exists unless you intend to migrate state.
    prefix = "terraform/terraform-gke.tfstate"
  }
}
