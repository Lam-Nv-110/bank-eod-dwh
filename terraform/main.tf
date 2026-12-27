# Resources managed by Terraform: the R2 data lake bucket and the
# PostgreSQL warehouse objects (database, schemas, roles, privileges).
# Names and privileges follow contracts.md v2, section 2.

# --- Cloudflare R2 ---------------------------------------------------------

resource "cloudflare_r2_bucket" "lake" {
  account_id    = var.cloudflare_account_id
  name          = var.r2_bucket_name
  location      = var.r2_location
  storage_class = "Standard"
  # Delete every object on "terraform destroy" so the bucket can be removed.
  # Replaces a separate empty-bucket script.
  force_destroy = true
}

# --- Roles (cluster level) -------------------------------------------------
# password_wo is write-only: sent to Postgres but never saved in state (D030).
# To rotate a password: change it in .env and bump password_wo_version.

resource "postgresql_role" "pipeline" {
  name                = var.pipeline_role
  login               = true
  password_wo         = var.pipeline_password
  password_wo_version = 1
}

resource "postgresql_role" "analyst" {
  name                = var.analyst_role
  login               = true
  password_wo         = var.analyst_password
  password_wo_version = 1
}

# --- Database and schemas --------------------------------------------------

resource "postgresql_database" "dwh" {
  name     = var.pg_database
  owner    = var.pg_admin_user
  encoding = "UTF8"
  # Created after the roles and dropped before them, so "destroy" never fails
  # because a role still owns objects inside the database.
  depends_on = [postgresql_role.pipeline, postgresql_role.analyst]
}

resource "postgresql_schema" "layer" {
  for_each = toset(var.schemas)

  name     = each.key
  database = postgresql_database.dwh.name
  owner    = var.pg_admin_user
  # Also drop tables inside the schema on destroy.
  drop_cascade = true
}

# --- Lock down PUBLIC ------------------------------------------------------

# Nobody can connect to bank_dwh unless granted CONNECT explicitly.
resource "postgresql_grant" "public_database" {
  database    = postgresql_database.dwh.name
  role        = "public"
  object_type = "database"
  privileges  = []
}

# PUBLIC keeps USAGE on schema "public" but never CREATE.
resource "postgresql_grant" "public_schema" {
  database    = postgresql_database.dwh.name
  role        = "public"
  schema      = "public"
  object_type = "schema"
  privileges  = ["USAGE"]
}

# --- pipeline: connect + read/write every layer ----------------------------

resource "postgresql_grant" "pipeline_database" {
  database    = postgresql_database.dwh.name
  role        = postgresql_role.pipeline.name
  object_type = "database"
  privileges  = ["CONNECT", "TEMPORARY"]
}

resource "postgresql_grant" "pipeline_schemas" {
  for_each = postgresql_schema.layer

  database    = postgresql_database.dwh.name
  role        = postgresql_role.pipeline.name
  schema      = each.value.name
  object_type = "schema"
  privileges  = ["USAGE", "CREATE"]
}

# --- analyst: connect + read core and reports only -------------------------

resource "postgresql_grant" "analyst_database" {
  database    = postgresql_database.dwh.name
  role        = postgresql_role.analyst.name
  object_type = "database"
  privileges  = ["CONNECT"]
}

resource "postgresql_grant" "analyst_schemas" {
  for_each = toset(var.analyst_schemas)

  database    = postgresql_database.dwh.name
  role        = postgresql_role.analyst.name
  schema      = postgresql_schema.layer[each.key].name
  object_type = "schema"
  privileges  = ["USAGE"]
}

# Every table or view that pipeline creates in core/reports in the future
# is automatically readable by analyst, even after dbt drops and recreates it.
resource "postgresql_default_privileges" "analyst_select" {
  for_each = toset(var.analyst_schemas)

  database    = postgresql_database.dwh.name
  owner       = postgresql_role.pipeline.name
  role        = postgresql_role.analyst.name
  schema      = postgresql_schema.layer[each.key].name
  object_type = "table"
  privileges  = ["SELECT"]
}