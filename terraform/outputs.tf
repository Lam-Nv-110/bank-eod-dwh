# Values printed after "terraform apply" and readable with "terraform output".

output "r2_bucket_name" {
  description = "Data lake bucket."
  value       = cloudflare_r2_bucket.lake.name
}

output "r2_bucket_location" {
  description = "Location hint of the bucket."
  value       = lower(cloudflare_r2_bucket.lake.location)
}

output "database_name" {
  description = "Warehouse database."
  value       = postgresql_database.dwh.name
}

output "schemas" {
  description = "Warehouse schemas."
  value       = sort([for s in postgresql_schema.layer : s.name])
}

output "roles" {
  description = "Login roles."
  value = {
    pipeline = postgresql_role.pipeline.name
    analyst  = postgresql_role.analyst.name
  }
}