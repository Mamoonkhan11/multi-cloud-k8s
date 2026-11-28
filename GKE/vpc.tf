module "vpc" {
  source  = "terraform-google-modules/network/google"
  version = "~> 18.0"

  project_id   = var.project_id
  network_name = local.vpc_name
  routing_mode = var.routing_mode

  subnets = [
    {
      subnet_name           = local.subnet_name
      subnet_ip             = var.subnet_cidr
      subnet_region         = var.gcp_region
      subnet_private_access = tostring(var.subnet_private_access)
      subnet_flow_logs      = tostring(var.subnet_flow_logs)
    }
  ]

  secondary_ranges = {
    (local.subnet_name) = [
      {
        range_name    = local.pods_range_name
        ip_cidr_range = var.pods_cidr
      },
      {
        range_name    = local.services_range_name
        ip_cidr_range = var.services_cidr
      }
    ]
  }
}

module "cloud_nat" {
  source  = "terraform-google-modules/cloud-nat/google"
  version = "~> 7.0"
  count   = var.enable_cloud_nat ? 1 : 0

  project_id    = var.project_id
  region        = var.gcp_region
  router        = "${local.vpc_name}-router"
  create_router = true
  network       = module.vpc.network_name
}
