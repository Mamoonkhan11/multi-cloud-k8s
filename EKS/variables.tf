################################################################################
# General & Region Variables
################################################################################

variable "aws_region" {
  description = "AWS region where the VPC and EKS cluster will be provisioned."
  type        = string
  default     = "us-east-1"
  nullable    = false

  validation {
    condition     = can(regex("^[a-z]{2}(-[a-z]+)+-[0-9]+$", var.aws_region))
    error_message = "aws_region must be a valid AWS region identifier (e.g., us-east-1)."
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

variable "tags" {
  description = "Additional tags to apply to all resources."
  type        = map(string)
  default     = {}
  nullable    = false
}

################################################################################
# VPC & Subnet Variables (terraform-aws-modules/vpc/aws)
################################################################################

variable "vpc_name" {
  description = "Name of the VPC. Defaults to '<cluster_name>-vpc' when null."
  type        = string
  default     = null
}

variable "vpc_cidr" {
  description = "IPv4 CIDR block for the VPC."
  type        = string
  default     = "10.0.0.0/16"
  nullable    = false

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "vpc_cidr must be a valid IPv4 CIDR block (e.g., 10.0.0.0/16)."
  }
}

variable "availability_zones" {
  description = "List of Availability Zones to deploy subnets into. Leave empty to auto-select from the region."
  type        = list(string)
  default     = []
  nullable    = false
}

variable "private_subnets" {
  description = "List of CIDR blocks for private subnets (used by EKS worker nodes)."
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
  nullable    = false

  validation {
    condition     = length(var.private_subnets) >= 2 && alltrue([for cidr in var.private_subnets : can(cidrhost(cidr, 0))])
    error_message = "private_subnets must contain at least 2 valid IPv4 CIDR blocks (EKS requires subnets in at least 2 Availability Zones)."
  }
}

variable "public_subnets" {
  description = "List of CIDR blocks for public subnets (used by NAT Gateways and internet-facing load balancers)."
  type        = list(string)
  default     = ["10.0.101.0/24", "10.0.102.0/24", "10.0.103.0/24"]
  nullable    = false

  validation {
    condition     = alltrue([for cidr in var.public_subnets : can(cidrhost(cidr, 0))])
    error_message = "All entries in public_subnets must be valid IPv4 CIDR blocks."
  }
}

variable "intra_subnets" {
  description = "List of CIDR blocks for intra subnets (isolated subnets with no internet route, used by the EKS control plane when provided)."
  type        = list(string)
  default     = ["10.0.201.0/24", "10.0.202.0/24", "10.0.203.0/24"]
  nullable    = false

  validation {
    condition     = alltrue([for cidr in var.intra_subnets : can(cidrhost(cidr, 0))])
    error_message = "All entries in intra_subnets must be valid IPv4 CIDR blocks."
  }
}

variable "enable_nat_gateway" {
  description = "Whether to provision NAT Gateways for private subnets."
  type        = bool
  default     = true
  nullable    = false
}

variable "single_nat_gateway" {
  description = "Whether to provision a single shared NAT Gateway across all private networks."
  type        = bool
  default     = true
  nullable    = false
}

variable "one_nat_gateway_per_az" {
  description = "Whether to provision one NAT Gateway per Availability Zone."
  type        = bool
  default     = false
  nullable    = false
}

variable "enable_dns_hostnames" {
  description = "Whether to enable DNS hostnames in the VPC (required for EKS)."
  type        = bool
  default     = true
  nullable    = false
}

variable "enable_dns_support" {
  description = "Whether to enable DNS support in the VPC (required for EKS)."
  type        = bool
  default     = true
  nullable    = false
}

variable "public_subnet_tags" {
  description = "Additional tags for public subnets."
  type        = map(string)
  default     = {}
  nullable    = false
}

variable "private_subnet_tags" {
  description = "Additional tags for private subnets."
  type        = map(string)
  default     = {}
  nullable    = false
}

################################################################################
# EKS Cluster Variables (terraform-aws-modules/eks/aws v21)
################################################################################

variable "cluster_name" {
  description = "Name of the EKS cluster."
  type        = string
  default     = "eks-cluster"
  nullable    = false

  validation {
    condition     = can(regex("^[a-zA-Z][a-zA-Z0-9-]{0,99}$", var.cluster_name))
    error_message = "cluster_name must start with a letter, contain only alphanumeric characters or hyphens, and be at most 100 characters."
  }
}

variable "kubernetes_version" {
  description = "Kubernetes version for the EKS cluster."
  type        = string
  default     = "1.32"
  nullable    = false

  validation {
    condition     = can(regex("^1\\.[0-9]{2}$", var.kubernetes_version))
    error_message = "kubernetes_version must be in 'major.minor' format (e.g., 1.32)."
  }
}

variable "endpoint_public_access" {
  description = "Whether the Amazon EKS public API server endpoint is enabled."
  type        = bool
  default     = true
  nullable    = false
}

variable "endpoint_private_access" {
  description = "Whether the Amazon EKS private API server endpoint is enabled."
  type        = bool
  default     = true
  nullable    = false
}

variable "endpoint_public_access_cidrs" {
  description = "List of CIDR blocks allowed to access the EKS public API server endpoint. Restrict from 0.0.0.0/0 in production."
  type        = list(string)
  default     = ["0.0.0.0/0"]
  nullable    = false

  validation {
    condition     = alltrue([for cidr in var.endpoint_public_access_cidrs : can(cidrhost(cidr, 0))])
    error_message = "All entries in endpoint_public_access_cidrs must be valid IPv4 CIDR blocks."
  }
}

variable "enable_cluster_creator_admin_permissions" {
  description = "Whether to grant cluster-admin access to the IAM principal creating the cluster."
  type        = bool
  default     = true
  nullable    = false
}

variable "enabled_log_types" {
  description = "List of control plane log types to enable (api, audit, authenticator, controllerManager, scheduler)."
  type        = list(string)
  default     = ["api", "audit", "authenticator"]
  nullable    = false

  validation {
    condition     = alltrue([for t in var.enabled_log_types : contains(["api", "audit", "authenticator", "controllerManager", "scheduler"], t)])
    error_message = "enabled_log_types may only contain: api, audit, authenticator, controllerManager, scheduler."
  }
}

variable "cluster_addons" {
  description = "Map of EKS add-on configurations to install on the cluster."
  type        = map(any)
  default = {
    coredns = {
      most_recent = true
    }
    eks-pod-identity-agent = {
      most_recent    = true
      before_compute = true
    }
    kube-proxy = {
      most_recent = true
    }
    vpc-cni = {
      most_recent    = true
      before_compute = true
    }
  }
  nullable = false
}

variable "eks_managed_node_groups" {
  description = "Map of EKS managed node group definitions."
  type        = map(any)
  default = {
    general = {
      ami_type       = "AL2023_x86_64_STANDARD"
      instance_types = ["t3.small"]
      capacity_type  = "ON_DEMAND"

      min_size     = 1
      max_size     = 3
      desired_size = 3
    }
  }
  nullable = false
}
