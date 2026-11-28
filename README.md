# Terraform-Kube

Infrastructure as Code (IaC) configurations for provisioning managed Kubernetes clusters and their underlying VPC networking on AWS (**EKS**) and Google Cloud (**GKE**) using official Terraform Registry modules.

## Repository Structure

```text
.
├── .gitignore
├── README.md
├── EKS/
│   ├── backend.tf
│   ├── eks.tf
│   ├── locals.tf
│   ├── outputs.tf
│   ├── terraform.tfvars.example
│   ├── variables.tf
│   ├── versions.tf
│   └── vpc.tf
└── GKE/
    ├── backend.tf
    ├── gke.tf
    ├── locals.tf
    ├── outputs.tf
    ├── terraform.tfvars.example
    ├── variables.tf
    ├── versions.tf
    └── vpc.tf
```

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/downloads) `>= 1.10.0`
- For **EKS**: AWS CLI configured with credentials and an existing S3 bucket for remote state
- For **GKE**: Google Cloud SDK (`gcloud`) authenticated with a GCP project and an existing GCS bucket for remote state
- `kubectl` for cluster access

## Usage

### 1. EKS (`EKS/`)

1. Review [EKS/backend.tf](EKS/backend.tf) and verify the S3 `bucket`, `key`, and `region`.
2. Copy the example variables file and customize values:
   ```powershell
   Copy-Item EKS\terraform.tfvars.example EKS\terraform.tfvars
   ```
3. Initialize, review, and apply:
   ```powershell
   cd EKS
   terraform init
   terraform plan
   terraform apply
   ```
4. Configure `kubectl` using the `configure_kubectl` output:
   ```powershell
   terraform output -raw configure_kubectl
   ```

### 2. GKE (`GKE/`)

1. Review [GKE/backend.tf](GKE/backend.tf) and verify the GCS `bucket` and `prefix`.
2. Copy the example variables file and customize values:
   ```powershell
   Copy-Item GKE\terraform.tfvars.example GKE\terraform.tfvars
   ```
3. Initialize, review, and apply:
   ```powershell
   cd GKE
   terraform init
   terraform plan
   terraform apply
   ```
4. Configure `kubectl` using the `configure_kubectl` output:
   ```powershell
   terraform output -raw configure_kubectl
   ```

## Security & Operational Notes

- **API Server Access:** Both stacks default `endpoint_public_access_cidrs` / `master_authorized_networks` to `0.0.0.0/0` for initial setup convenience. Restrict these CIDRs to your corporate/VPN IP ranges for production environments.
- **Destroying GKE:** `deletion_protection` defaults to `false` for dev convenience. If set to `true` in state, run `terraform apply` with `deletion_protection = false` before running `terraform destroy`.
- **State Files:** Never commit `*.tfstate`, `*.tfvars`, or `.terraform/` directories to version control. Commit `.terraform.lock.hcl` to keep provider versions reproducible.
