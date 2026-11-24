variable "project_id" {
  description = "GCP project that hosts the services"
  type        = string
}

variable "project_number" {
  description = "Number of the same project (appears in default bucket and service account names)"
  type        = string
}

variable "default_region" {
  type    = string
  default = "asia-northeast3"
}

variable "service_env" {
  description = "Plain environment values per Cloud Run service, keyed by resource name and then by variable name. Secrets are not here: they are Secret Manager references in main.tf."
  type        = map(map(string))
}
