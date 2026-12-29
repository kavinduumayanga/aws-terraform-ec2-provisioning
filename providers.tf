provider "aws" {
  region  = "us-east-1"
  profile = "terraops"

  default_tags {
    tags = {
      Project     = "TerraOps"
      Environment = "dev"
      ManagedBy   = "Terraform"
    }
  }
}