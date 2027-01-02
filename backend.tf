terraform {
  backend "s3" {
    bucket       = "terraops-tfstate-kavinduumayanga"
    key          = "dev/terraform.tfstate"
    region       = "us-east-1"
    profile      = "terraops"
    encrypt      = true
    use_lockfile = true
  }
}