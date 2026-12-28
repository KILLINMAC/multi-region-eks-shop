terraform {
  backend "s3" {
    bucket = "s3-bucket-2-killinmac-743610859890"
    key    = "us/terraform.tfstate"
    region = "ap-south-1"
  }
}
