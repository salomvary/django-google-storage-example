variable "project" {
  type        = string
  description = "Google Cloud project ID"
}

variable "developer_google_account_email" {
  type        = string
  description = "Developer's Google Cloud account email"
}

provider "google" {
  project = var.project
}

data "google_project" "project" {
}

# Using service account credentials will fail if this is not enabled
resource "google_project_service" "iamcredentials" {
  project = data.google_project.project.project_id
  service = "iamcredentials.googleapis.com"
}

resource "google_storage_bucket" "default" {
  name     = "django-default-storage-${data.google_project.project.number}"
  location = "US"
  # Change this to false in production!
  force_destroy = true
}

# The service account to be used by Django to access the bucket
resource "google_service_account" "django_storage" {
  project      = data.google_project.project.project_id
  account_id   = "django-storage"
  display_name = "Django Storage"
}

# Allow reading and writing and deleting objects in the bucket
resource "google_storage_bucket_iam_member" "django_storage" {
  bucket = google_storage_bucket.default.name
  role   = "roles/storage.objectUser"
  member = "serviceAccount:${google_service_account.django_storage.email}"
}

# For signing in local development, both the service account and the developer
# need to have the serviceAccountTokenCreator role (which is not even granted
# by default for users with Owner role). This is only needed for URL signing,
# because that uses service account impersonation, for which this role is required.
# See here: https://cloud.google.com/docs/authentication/use-service-account-impersonation#required-roles
resource "google_project_iam_member" "django_storage_service_account_token_creator" {
  project = data.google_project.project.project_id
  member  = "serviceAccount:${google_service_account.django_storage.email}"
  role    = "roles/iam.serviceAccountTokenCreator"
}

resource "google_project_iam_member" "developer_account_token_creator" {
  project = data.google_project.project.project_id
  member  = "user:${var.developer_google_account_email}"
  role    = "roles/iam.serviceAccountTokenCreator"
}

resource "google_service_account_key" "django_storage_key" {
  service_account_id = google_service_account.django_storage.name
}

output "GS_BUCKET_NAME" {
  value       = google_storage_bucket.default.name
  description = "Storage bucket name"
}

output "GS_SA_EMAIL" {
  value       = google_service_account.django_storage.email
  description = "Service account email"
}

output "GS_CREDENTIALS" {
  value       = nonsensitive(google_service_account_key.django_storage_key.private_key)
  description = "Service account base64 encoded private key in JSON format"
}
