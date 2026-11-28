data "google_compute_zones" "available" {
  project = var.project_id
  region  = var.gcp_region
  status  = "UP"
}

locals {
  zones = length(var.zones) > 0 ? var.zones : slice(
    data.google_compute_zones.available.names,
    0,
    min(3, length(data.google_compute_zones.available.names))
  )

  vpc_name            = coalesce(var.vpc_name, "${var.cluster_name}-vpc")
  subnet_name         = coalesce(var.subnet_name, "${var.cluster_name}-subnet")
  pods_range_name     = coalesce(var.pods_range_name, "${var.cluster_name}-pods")
  services_range_name = coalesce(var.services_range_name, "${var.cluster_name}-services")

  common_labels = merge(
    {
      environment = var.environment
      managed_by  = "terraform"
    },
    var.labels
  )
}
