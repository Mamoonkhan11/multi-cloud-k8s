module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 21.0"

  name               = var.cluster_name
  kubernetes_version = var.kubernetes_version

  endpoint_public_access                   = var.endpoint_public_access
  endpoint_private_access                  = var.endpoint_private_access
  endpoint_public_access_cidrs             = var.endpoint_public_access_cidrs
  enable_cluster_creator_admin_permissions = var.enable_cluster_creator_admin_permissions
  enabled_log_types                        = var.enabled_log_types

  vpc_id                   = module.vpc.vpc_id
  subnet_ids               = module.vpc.private_subnets
  control_plane_subnet_ids = length(var.intra_subnets) > 0 ? module.vpc.intra_subnets : module.vpc.private_subnets

  addons                  = var.cluster_addons
  eks_managed_node_groups = var.eks_managed_node_groups

  tags = local.common_tags
}
