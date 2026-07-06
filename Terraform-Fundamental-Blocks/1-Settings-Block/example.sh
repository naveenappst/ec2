# Settings Block
terraform {
  required_version = "value"

#Required terraform Providers

  required_providers {
    aws         = {
        source  = "hasicorp/aws"
        version = "value"
    }
  }

# Remote backend solution to store terraform state information
  backend "s3" {
    bucket = "abcd"
  }
}