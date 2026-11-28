terraform {
  backend "s3" {
    bucket       = "terraform-state-20000026"
    key          = "terraform/terraform-eks.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
