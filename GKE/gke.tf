module "gke" {
  source  = "terraform-google-modules/kubernetes-engine/google//modules/private-cluster"
  version = "~> 47.0"

  project_id         = var.project_id
  name               = var.cluster_name
  regional           = var.regional
  region             = var.gcp_region
  zones              = local.zones
  kubernetes_version = var.kubernetes_version
  release_channel    = var.release_channel

  network           = module.vpc.network_name
  subnetwork        = module.vpc.subnets_names[0]
  ip_range_pods     = local.pods_range_name
  ip_range_services = local.services_range_name

  enable_private_endpoint    = var.enable_private_endpoint
  enable_private_nodes       = var.enable_private_nodes
  master_ipv4_cidr_block     = var.master_ipv4_cidr_block
  master_authorized_networks = var.master_authorized_networks

  http_load_balancing        = var.http_load_balancing
  horizontal_pod_autoscaling = var.horizontal_pod_autoscaling
  network_policy             = var.network_policy

  remove_default_node_pool = var.remove_default_node_pool
  deletion_protection      = var.deletion_protection
  node_pools               = var.node_pools
  node_pools_oauth_scopes  = var.node_pools_oauth_scopes
  node_pools_labels        = var.node_pools_labels
  node_pools_tags          = var.node_pools_tags

  cluster_resource_labels = local.common_labels

  depends_on = [module.vpc]
}
