terraform {
  required_version = ">= 1.5"
  
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "ap-northeast-2"  # 서울 리전
  
  default_tags {
    tags = {
      Project     = "SETA"
      Environment = "development"
      ManagedBy   = "Terraform"
      Team        = "Infrastructure"
    }
  }
}