terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "eu-central-1"

  default_tags {
    tags = {
      Project   = "shelful"
      ManagedBy = "Terraform"
      Purpose   = "TerraformState"
    }
  }
}
