terraform {
  backend "s3" {
    bucket       = "campuscore-terraform-state-494191147255"
    key          = "campuscore/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}
