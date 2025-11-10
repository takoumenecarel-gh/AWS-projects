# The backend.tf file
terraform {
  backend "s3" {
    bucket       = "w7-ct-terraform-bucket"
    key          = "utc-app/terraform.tfstate"
    region       = "us-east-1"
    use_lockfile = false
  }
}