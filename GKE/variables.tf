################################################################################
# General, Project & Region Variables
################################################################################

variable "gcloud-project-510410" {
  description = "GCP project ID where the VPC and GKE cluster will be provisioned."
  type        = string
}

variable "gcp_region" {
  description = "GCP region where the VPC subnet and GKE cluster will be provisioned."
  type        = string
  default     = "us-central1"
}

variable "environment" {
  description = "Deployment environment name (e.g., dev, staging, prod)."
  type        = string
  default     = "dev"
}

variable "labels" {
  description = "Additional labels to apply to all supported GCP resources."
  type        = map(string)
  default     = {}
}

################################################################################
# VPC & Subnet Variables (terraform-google-modules/network/google)
################################################################################

variable "vpc_name" {
  description = "Name of the VPC network. Defaults to '<cluster_name>-vpc' when null."
  type        = string
  default     = null
}

variable "routing_mode" {
  description = "VPC network routing mode (REGIONAL or GLOBAL)."
  type        = string
  default     = "GLOBAL"
}

variable "subnet_name" {
  description = "Name of the primary GKE subnet. Defaults to '<cluster_name>-subnet' when null."
  type        = string
  default     = null
}

variable "subnet_cidr" {
  description = "Primary IPv4 CIDR block for the GKE nodes subnet."
  type        = string
  default     = "10.0.0.0/20"
}

variable "pods_range_name" {
  description = "Secondary IP range name for GKE pods. Defaults to '<cluster_name>-pods' when null."
  type        = string
  default     = null
}

variable "pods_cidr" {
  description = "Secondary IPv4 CIDR block for GKE pods."
  type        = string
  default     = "10.16.0.0/14"
}

variable "services_range_name" {
  description = "Secondary IP range name for GKE services. Defaults to '<cluster_name>-services' when null."
  type        = string
  default     = null
}

variable "services_cidr" {
  description = "Secondary IPv4 CIDR block for GKE services."
  type        = string
  default     = "10.20.0.0/20"
}

variable "subnet_private_access" {
  description = "Whether Private Google Access is enabled on the GKE subnet."
  type        = bool
  default     = true
}

variable "subnet_flow_logs" {
  description = "Whether VPC flow logs are enabled on the GKE subnet."
  type        = bool
  default     = false
}

variable "enable_cloud_nat" {
  description = "Whether to provision a Cloud Router and Cloud NAT for outbound internet access from private GKE nodes."
  type        = bool
  default     = true
}

################################################################################
# GKE Cluster Variables (terraform-google-modules/kubernetes-engine/google)
################################################################################

variable "cluster_name" {
  description = "Name of the GKE cluster."
  type        = string
  default     = "gke-cluster"
}

variable "regional" {
  description = "Whether to deploy a regional cluster (true) or zonal cluster (false)."
  type        = bool
  default     = true
}

variable "zones" {
  description = "List of GCP zones for cluster nodes. Leave empty to auto-select from the region."
  type        = list(string)
  default     = []
}

variable "kubernetes_version" {
  description = "Kubernetes version for the GKE cluster (e.g., 'latest' or a specific version)."
  type        = string
  default     = "latest"
}

variable "release_channel" {
  description = "GKE release channel (UNSPECIFIED, RAPID, REGULAR, or STABLE)."
  type        = string
  default     = "REGULAR"
}

variable "enable_private_endpoint" {
  description = "Whether the GKE control plane endpoint is accessible only via private IP."
  type        = bool
  default     = false
}

variable "enable_private_nodes" {
  description = "Whether GKE worker nodes have internal IP addresses only."
  type        = bool
  default     = true
}

variable "master_ipv4_cidr_block" {
  description = "The /28 IPv4 CIDR block for the GKE control plane VPC peering network."
  type        = string
  default     = "172.16.0.0/28"
}

variable "master_authorized_networks" {
  description = "List of CIDR blocks authorized to access the GKE control plane endpoint."
  type = list(object({
    cidr_block   = string
    display_name = string
  }))
  default = [
    {
      cidr_block   = "0.0.0.0/0"
      display_name = "all"
    }
  ]
}

variable "http_load_balancing" {
  description = "Whether to enable the HTTP (L7) load balancing add-on."
  type        = bool
  default     = true
}

variable "horizontal_pod_autoscaling" {
  description = "Whether to enable horizontal pod autoscaling."
  type        = bool
  default     = true
}

variable "network_policy" {
  description = "Whether to enable network policy enforcement on the cluster."
  type        = bool
  default     = false
}

variable "remove_default_node_pool" {
  description = "Whether to remove the default node pool so only custom node_pools are used."
  type        = bool
  default     = true
}

variable "node_pools" {
  description = "List of maps defining GKE node pools."
  type        = list(map(any))
  default = [
    {
      name               = "general-pool"
      machine_type       = "e2-medium"
      min_count          = 1
      max_count          = 3
      initial_node_count = 1
      disk_size_gb       = 50
      disk_type          = "pd-balanced"
      image_type         = "COS_CONTAINERD"
      auto_repair        = true
      auto_upgrade       = true
      preemptible        = false
    }
  ]
}

variable "node_pools_oauth_scopes" {
  description = "Map of lists containing OAuth scopes per node pool (use 'all' to apply to every pool)."
  type        = map(list(string))
  default = {
    all = [
      "https://www.googleapis.com/auth/logging.write",
      "https://www.googleapis.com/auth/monitoring",
      "https://www.googleapis.com/auth/devstorage.read_only",
    ]
  }
}

variable "node_pools_labels" {
  description = "Map of maps containing Kubernetes labels per node pool."
  type        = map(map(string))
  default = {
    all = {}
  }
}

variable "node_pools_tags" {
  description = "Map of lists containing GCE network tags per node pool."
  type        = map(list(string))
  default = {
    all = ["gke-node"]
  }
}
