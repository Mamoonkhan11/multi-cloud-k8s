################################################################################
# General, Project & Region Variables
################################################################################

variable "project_id" {
  description = "GCP project ID where the VPC and GKE cluster will be provisioned."
  type        = string
  default     = "project-id"
  nullable    = false

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.project_id))
    error_message = "project_id must be a valid GCP project ID (6-30 lowercase letters, digits, or hyphens)."
  }
}

variable "gcp_region" {
  description = "GCP region where the VPC subnet and GKE cluster will be provisioned."
  type        = string
  default     = "us-central1"
  nullable    = false

  validation {
    condition     = can(regex("^[a-z]+-[a-z]+[0-9]+$", var.gcp_region))
    error_message = "gcp_region must be a valid GCP region identifier (e.g., us-central1)."
  }
}

variable "environment" {
  description = "Deployment environment name (e.g., dev, staging, prod)."
  type        = string
  default     = "dev"
  nullable    = false

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.environment))
    error_message = "environment must contain only lowercase letters, numbers, and hyphens."
  }
}

variable "labels" {
  description = "Additional labels to apply to all supported GCP resources."
  type        = map(string)
  default     = {}
  nullable    = false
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
  nullable    = false

  validation {
    condition     = contains(["REGIONAL", "GLOBAL"], var.routing_mode)
    error_message = "routing_mode must be either REGIONAL or GLOBAL."
  }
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
  nullable    = false

  validation {
    condition     = can(cidrhost(var.subnet_cidr, 0))
    error_message = "subnet_cidr must be a valid IPv4 CIDR block."
  }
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
  nullable    = false

  validation {
    condition     = can(cidrhost(var.pods_cidr, 0))
    error_message = "pods_cidr must be a valid IPv4 CIDR block."
  }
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
  nullable    = false

  validation {
    condition     = can(cidrhost(var.services_cidr, 0))
    error_message = "services_cidr must be a valid IPv4 CIDR block."
  }
}

variable "subnet_private_access" {
  description = "Whether Private Google Access is enabled on the GKE subnet."
  type        = bool
  default     = true
  nullable    = false
}

variable "subnet_flow_logs" {
  description = "Whether VPC flow logs are enabled on the GKE subnet."
  type        = bool
  default     = false
  nullable    = false
}

variable "enable_cloud_nat" {
  description = "Whether to provision a Cloud Router and Cloud NAT for outbound internet access from private GKE nodes."
  type        = bool
  default     = true
  nullable    = false
}

################################################################################
# GKE Cluster Variables (terraform-google-modules/kubernetes-engine/google)
################################################################################

variable "cluster_name" {
  description = "Name of the GKE cluster."
  type        = string
  default     = "gke-cluster"
  nullable    = false

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{0,39}$", var.cluster_name))
    error_message = "cluster_name must start with a lowercase letter, contain only lowercase letters, numbers, or hyphens, and be at most 40 characters."
  }
}

variable "regional" {
  description = "Whether to deploy a regional cluster (true) or zonal cluster (false)."
  type        = bool
  default     = true
  nullable    = false
}

variable "zones" {
  description = "List of GCP zones for cluster nodes. Leave empty to auto-select from the region."
  type        = list(string)
  default     = []
  nullable    = false
}

variable "kubernetes_version" {
  description = "Kubernetes version for the GKE cluster (e.g., 'latest' or a specific version)."
  type        = string
  default     = "latest"
  nullable    = false
}

variable "release_channel" {
  description = "GKE release channel (UNSPECIFIED, RAPID, REGULAR, STABLE, or EXTENDED)."
  type        = string
  default     = "REGULAR"
  nullable    = false

  validation {
    condition     = contains(["UNSPECIFIED", "RAPID", "REGULAR", "STABLE", "EXTENDED"], var.release_channel)
    error_message = "release_channel must be one of: UNSPECIFIED, RAPID, REGULAR, STABLE, EXTENDED."
  }
}

variable "enable_private_endpoint" {
  description = "Whether the GKE control plane endpoint is accessible only via private IP."
  type        = bool
  default     = false
  nullable    = false
}

variable "enable_private_nodes" {
  description = "Whether GKE worker nodes have internal IP addresses only."
  type        = bool
  default     = true
  nullable    = false
}

variable "master_ipv4_cidr_block" {
  description = "The /28 IPv4 CIDR block for the GKE control plane VPC peering network."
  type        = string
  default     = "172.16.0.0/28"
  nullable    = false

  validation {
    condition     = endswith(var.master_ipv4_cidr_block, "/28") && can(cidrhost(var.master_ipv4_cidr_block, 0))
    error_message = "master_ipv4_cidr_block must be a valid /28 IPv4 CIDR block."
  }
}

variable "master_authorized_networks" {
  description = "List of CIDR blocks authorized to access the GKE control plane endpoint. Restrict from 0.0.0.0/0 in production."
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
  nullable = false

  validation {
    condition     = alltrue([for net in var.master_authorized_networks : can(cidrhost(net.cidr_block, 0))])
    error_message = "Every cidr_block in master_authorized_networks must be a valid IPv4 CIDR block."
  }
}

variable "http_load_balancing" {
  description = "Whether to enable the HTTP (L7) load balancing add-on."
  type        = bool
  default     = true
  nullable    = false
}

variable "horizontal_pod_autoscaling" {
  description = "Whether to enable horizontal pod autoscaling."
  type        = bool
  default     = true
  nullable    = false
}

variable "network_policy" {
  description = "Whether to enable network policy enforcement on the cluster."
  type        = bool
  default     = false
  nullable    = false
}

variable "remove_default_node_pool" {
  description = "Whether to remove the default node pool so only custom node_pools are used."
  type        = bool
  default     = true
  nullable    = false
}

variable "deletion_protection" {
  description = "Whether or not to allow Terraform to destroy the GKE cluster (must be false before running terraform destroy)."
  type        = bool
  default     = false
  nullable    = false
}

variable "node_pools" {
  description = "List of maps defining GKE node pools (note: min_count, max_count, and initial_node_count are per zone)."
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
  nullable = false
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
  nullable = false
}

variable "node_pools_labels" {
  description = "Map of maps containing Kubernetes labels per node pool."
  type        = map(map(string))
  default = {
    all = {}
  }
  nullable = false
}

variable "node_pools_tags" {
  description = "Map of lists containing GCE network tags per node pool."
  type        = map(list(string))
  default = {
    all = ["gke-node"]
  }
  nullable = false
}
