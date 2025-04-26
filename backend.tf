terraform {
  backend "s3" {
    access_key  = TF_VAR_access_key
    secret_key  = TF_VAR_secret_key
    bucket      = "ralf"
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
