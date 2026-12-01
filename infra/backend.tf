# Remote state in Huawei Cloud OBS via the S3-compatible backend.
# Ref: https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/guides/remote_state_backend
#
# Backend blocks cannot use variables, so values are hardcoded here.
# The bucket must exist before `terraform init`.
#
# Credentials are NOT stored here. Before `terraform init`, export:
#   AWS_ACCESS_KEY_ID=<huawei cloud AK>
#   AWS_SECRET_ACCESS_KEY=<huawei cloud SK>
#   AWS_REQUEST_CHECKSUM_CALCULATION=when_required    # required for Terraform >= 1.11.1
#   AWS_RESPONSE_CHECKSUM_VALIDATION=when_required    # required for Terraform >= 1.11.1
terraform {
  backend "s3" {
    bucket = "ralf-tf"
    key    = "ralf.tfstate"
    region = "af-south-1"

    endpoints = {
      s3 = "https://obs.af-south-1.myhuaweicloud.com"
    }

    # Mandatory for Huawei Cloud OBS
    skip_region_validation      = true
    skip_credentials_validation = true
    skip_metadata_api_check     = true
    skip_requesting_account_id  = true
    skip_s3_checksum            = true
  }
}
