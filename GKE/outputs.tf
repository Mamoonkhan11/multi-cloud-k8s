################################################################################
# VPC Outputs
################################################################################

output "network_name" {
  description = "Name of the VPC network."
  value       = module.vpc.network_name
}

output "network_self_link" {
  description = "Self-link of the VPC network."
  value       = module.vpc.network_self_link
}

output "subnets_names" {
  description = "Names of the subnets created in the VPC."
  value       = module.vpc.subnets_names
}

output "subnets_ips" {
  description = "IP CIDR ranges of the subnets created in the VPC."
  value       = module.vpc.subnets_ips
}

################################################################################
# GKE Outputs
################################################################################

output "cluster_id" {
  description = "ID of the GKE cluster."
  value       = module.gke.cluster_id
}

output "cluster_name" {
  description = "Name of the GKE cluster."
  value       = module.gke.name
}

output "cluster_location" {
  description = "Region or zone of the GKE cluster."
  value       = module.gke.location
}

output "cluster_endpoint" {
  description = "Endpoint for the GKE Kubernetes API server."
  value       = module.gke.endpoint
  sensitive   = true
}

output "cluster_ca_certificate" {
  description = "Base64 encoded certificate authority data for the GKE cluster."
  value       = module.gke.ca_certificate
  sensitive   = true
}

output "node_pools_names" {
  description = "List of node pool names created in the GKE cluster."
  value       = module.gke.node_pools_names
}

output "service_account" {
  description = "Default Google service account used by the GKE nodes."
  value       = module.gke.service_account
}

output "configure_kubectl" {
  description = "Command to configure kubectl for this GKE cluster."
  value       = "gcloud container clusters get-credentials ${module.gke.name} --location ${module.gke.location} --project ${var.project_id}"
}
