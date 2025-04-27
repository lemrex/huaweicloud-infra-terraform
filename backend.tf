terraform {
  backend "s3" {
    access_key  = "AWMHUOI9H7AU6HWI0DZR"
    secret_key  = "S7GBK4BehZ0p4lHiHVB1LvdgFBGjqhK0Uak8HnWw"
    bucket      = "ralf-tf"
    key         = "ralf.tfstate"
    region      = "af-south-1"
    endpoint    = "https://obs.af-south-1.myhuaweicloud.com"
    skip_region_validation      = true
    skip_credentials_validation = true
    skip_metadata_api_check     = true
    skip_requesting_account_id  = true
    skip_s3_checksum            = true
  }
}
