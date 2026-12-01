output "bucket_name" {
  description = "Name of the bucket"
  value       = huaweicloud_obs_bucket.obs.bucket
}

output "bucket_domain_name" {
  description = "Domain name of the bucket"
  value       = huaweicloud_obs_bucket.obs.bucket_domain_name
}
