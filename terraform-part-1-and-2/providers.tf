
terraform {
  backend "s3" {
    bucket         = "gtn-candidate-tfstate-bucket"
    key            = "assessment.tfstate"
    region         = "us-east-2"
  }
}
provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "Terraform"
    }
  }
}

