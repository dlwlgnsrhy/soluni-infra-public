resource "google_artifact_registry_repository" "cloud_run_source_deploy_asia_northeast3" {
  cleanup_policy_dry_run = false
  deletion_policy        = "DELETE"
  description            = "Cloud Run Source Deployments"
  format                 = "DOCKER"
  kms_key_name           = null
  labels                 = {}
  location               = "asia-northeast3"
  mode                   = "STANDARD_REPOSITORY"
  project                = var.project_id
  repository_id          = "cloud-run-source-deploy"
  vulnerability_scanning_config {
    enablement_config = null
  }
}

resource "google_artifact_registry_repository" "gcr_io_us" {
  cleanup_policy_dry_run = false
  deletion_policy        = "DELETE"
  description            = null
  format                 = "DOCKER"
  kms_key_name           = null
  labels                 = {}
  location               = "us"
  mode                   = "STANDARD_REPOSITORY"
  project                = var.project_id
  repository_id          = "gcr.io"
  vulnerability_scanning_config {
    enablement_config = null
  }
}

resource "google_storage_bucket" "global_cloudbuild_logs" {
  default_event_based_hold    = false
  deletion_policy             = "DELETE"
  enable_object_retention     = false
  force_destroy               = false
  labels                      = {}
  location                    = "US"
  name                        = "${var.project_number}-global-cloudbuild-logs"
  project                     = var.project_id
  public_access_prevention    = "inherited"
  requester_pays              = false
  rpo                         = "DEFAULT"
  storage_class               = "STANDARD"
  uniform_bucket_level_access = true
  hierarchical_namespace {
    enabled = false
  }
  lifecycle_rule {
    action {
      storage_class = null
      type          = "Delete"
    }
    condition {
      age                                     = 0
      created_before                          = null
      custom_time_before                      = null
      days_since_custom_time                  = 0
      days_since_noncurrent_time              = 0
      matches_prefix                          = []
      matches_storage_class                   = []
      matches_suffix                          = []
      noncurrent_time_before                  = null
      num_newer_versions                      = 1
      send_age_if_zero                        = false
      send_days_since_custom_time_if_zero     = false
      send_days_since_noncurrent_time_if_zero = false
      send_num_newer_versions_if_zero         = false
      size_above_bytes                        = 0
      size_below_bytes                        = 0
      with_state                              = "ANY"
    }
  }
  soft_delete_policy {
    retention_duration_seconds = 604800
  }
  versioning {
    enabled = true
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "google_service_account" "google_play_deployer" {
  account_id                   = "google-play-deployer"
  create_ignore_already_exists = null
  deletion_policy              = "DELETE"
  description                  = null
  disabled                     = false
  display_name                 = "google-play-deployer"
  project                      = var.project_id
}

resource "google_service_account" "sfx_read_gateway" {
  account_id                   = "sfx-read-gateway"
  create_ignore_already_exists = null
  deletion_policy              = "DELETE"
  description                  = "Solve-for-X의 GitHub Actions 읽기 전용 연결. 서비스 계정 키를 만들지 않고 Workload Identity Federation으로 사용."
  disabled                     = false
  display_name                 = "SFX Read Gateway"
  project                      = var.project_id
}

resource "google_service_account" "sfx_gmail_sender" {
  account_id                   = "sfx-gmail-sender"
  create_ignore_already_exists = null
  deletion_policy              = "DELETE"
  description                  = "Solve-for-x 접수 확인 메일 발송 전용"
  disabled                     = false
  display_name                 = "sfx-gmail-sender"
  project                      = var.project_id
}

resource "google_service_account" "soluni_b2b_backup" {
  account_id                   = "soluni-b2b-backup"
  create_ignore_already_exists = null
  deletion_policy              = "DELETE"
  description                  = null
  disabled                     = false
  display_name                 = "B2B 백업 올리기 전용"
  project                      = var.project_id
}

resource "google_service_account" "sfx_db_migrator" {
  account_id                   = "sfx-db-migrator"
  create_ignore_already_exists = null
  deletion_policy              = "DELETE"
  description                  = "운영 DB 마이그레이션 전용. workflow_dispatch로만 쓰인다."
  disabled                     = false
  display_name                 = "SFX DB migrator"
  project                      = var.project_id
}

resource "google_service_account" "sfx_report_sender" {
  account_id                   = "sfx-report-sender"
  create_ignore_already_exists = null
  deletion_policy              = "DELETE"
  description                  = "부서 보고서 전용. 도메인 위임 키 접근이 read-gateway(4개 저장소 공유)에 섞이지 않도록 분리한다."
  disabled                     = false
  display_name                 = "SFX founder report sender"
  project                      = var.project_id
}

resource "google_cloud_run_v2_service" "soluni_mail_relay" {
  annotations          = {}
  client               = "gcloud"
  client_version       = "529.0.0"
  custom_audiences     = []
  default_uri_disabled = false
  deletion_policy      = "DELETE"
  deletion_protection  = true
  description          = null
  iap_enabled          = false
  ingress              = "INGRESS_TRAFFIC_ALL"
  invoker_iam_disabled = false
  labels               = {}
  launch_stage         = "GA"
  location             = "asia-northeast3"
  name                 = "soluni-mail-relay"
  project              = var.project_id
  tags                 = null
  build_config {
    base_image               = null
    enable_automatic_updates = false
    environment_variables    = {}
    function_target          = null
    image_uri                = "asia-northeast3-docker.pkg.dev/${var.project_id}/cloud-run-source-deploy/soluni-mail-relay"
    service_account          = null
    source_location          = "gs://run-sources-${var.project_id}-asia-northeast3/services/soluni-mail-relay/source.zip"
    worker_pool              = null
  }
  scaling {
    manual_instance_count = 0
    max_instance_count    = 20
    min_instance_count    = 0
    scaling_mode          = null
  }
  template {
    annotations                      = {}
    encryption_key                   = null
    execution_environment            = null
    gpu_zonal_redundancy_disabled    = false
    health_check_disabled            = false
    labels                           = {}
    max_instance_request_concurrency = 10
    revision                         = null
    service_account                  = "sfx-gmail-sender@${var.project_id}.iam.gserviceaccount.com"
    session_affinity                 = false
    timeout                          = "15s"
    containers {
      args             = []
      base_image_uri   = null
      command          = []
      depends_on       = []
      image            = "asia-northeast3-docker.pkg.dev/${var.project_id}/cloud-run-source-deploy/soluni-mail-relay"
      name             = null
      sandbox_launcher = false
      working_dir      = null
      env {
        name  = "GMAIL_SA"
        value = var.service_env["soluni_mail_relay"]["GMAIL_SA"]
      }
      env {
        name  = "GMAIL_USER"
        value = var.service_env["soluni_mail_relay"]["GMAIL_USER"]
      }
      env {
        name  = "MAIL_FROM"
        value = var.service_env["soluni_mail_relay"]["MAIL_FROM"]
      }
      env {
        name  = "MAIL_FROM_NAME"
        value = var.service_env["soluni_mail_relay"]["MAIL_FROM_NAME"]
      }
      env {
        name  = "RELAY_API_KEY"
        value = null
        value_source {
          secret_key_ref {
            secret  = "soluni-mail-relay-key"
            version = "latest"
          }
        }
      }
      ports {
        container_port = 8080
        name           = "http1"
      }
      resources {
        cpu_idle = true
        limits = {
          cpu    = "1"
          memory = "512Mi"
        }
        startup_cpu_boost = true
      }
      startup_probe {
        failure_threshold     = 1
        initial_delay_seconds = 0
        period_seconds        = 240
        timeout_seconds       = 240
        tcp_socket {
          port = 8080
        }
      }
    }
    scaling {
      max_instance_count = 1
      min_instance_count = 0
    }
  }
  traffic {
    percent  = 100
    revision = null
    tag      = null
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_LATEST"
  }

  lifecycle {
    ignore_changes = [
      build_config,
      client,
      client_version,
      template[0].revision,
      template[0].containers[0].image,
      traffic,
    ]
    prevent_destroy = true
  }
}

resource "google_storage_bucket" "firebaseapphosting_sources_us_central1" {
  default_event_based_hold    = false
  deletion_policy             = "DELETE"
  enable_object_retention     = false
  force_destroy               = false
  labels                      = {}
  location                    = "US-CENTRAL1"
  name                        = "firebaseapphosting-sources-${var.project_number}-us-central1"
  project                     = var.project_id
  public_access_prevention    = "inherited"
  requester_pays              = false
  storage_class               = "STANDARD"
  uniform_bucket_level_access = false
  hierarchical_namespace {
    enabled = false
  }
  lifecycle_rule {
    action {
      storage_class = null
      type          = "Delete"
    }
    condition {
      age                                     = 30
      created_before                          = null
      custom_time_before                      = null
      days_since_custom_time                  = 0
      days_since_noncurrent_time              = 0
      matches_prefix                          = []
      matches_storage_class                   = []
      matches_suffix                          = []
      noncurrent_time_before                  = null
      num_newer_versions                      = 0
      send_age_if_zero                        = false
      send_days_since_custom_time_if_zero     = false
      send_days_since_noncurrent_time_if_zero = false
      send_num_newer_versions_if_zero         = false
      size_above_bytes                        = 0
      size_below_bytes                        = 0
      with_state                              = "ANY"
    }
  }
  soft_delete_policy {
    retention_duration_seconds = 604800
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "google_cloud_run_v2_service" "moon_whisper_analytics" {
  annotations          = {}
  client               = "gcloud"
  client_version       = "529.0.0"
  custom_audiences     = []
  default_uri_disabled = false
  deletion_policy      = "DELETE"
  deletion_protection  = true
  description          = null
  iap_enabled          = false
  ingress              = "INGRESS_TRAFFIC_ALL"
  invoker_iam_disabled = false
  labels               = {}
  launch_stage         = "GA"
  location             = "us-central1"
  name                 = "moon-whisper-analytics"
  project              = var.project_id
  tags                 = null
  scaling {
    manual_instance_count = 0
    max_instance_count    = 20
    min_instance_count    = 0
    scaling_mode          = null
  }
  template {
    annotations                   = {}
    encryption_key                = null
    execution_environment         = null
    gpu_zonal_redundancy_disabled = false
    health_check_disabled         = false
    labels = {
      db-password-rotated = "20261026"
    }
    max_instance_request_concurrency = 80
    revision                         = null
    service_account                  = "${var.project_number}-compute@developer.gserviceaccount.com"
    session_affinity                 = false
    timeout                          = "300s"
    containers {
      args             = []
      base_image_uri   = null
      command          = []
      depends_on       = []
      image            = "us-central1-docker.pkg.dev/${var.project_id}/moon-whisper-analytics/analytics:latest"
      name             = null
      sandbox_launcher = false
      working_dir      = null
      env {
        name  = "CLOUD_SQL_INSTANCE_ID"
        value = var.service_env["moon_whisper_analytics"]["CLOUD_SQL_INSTANCE_ID"]
      }
      env {
        name  = "DB_DATABASE"
        value = var.service_env["moon_whisper_analytics"]["DB_DATABASE"]
      }
      env {
        name  = "DB_ENCRYPTION_KEY"
        value = null
        value_source {
          secret_key_ref {
            secret  = "mw-umari-encryption-key"
            version = "latest"
          }
        }
      }
      env {
        name  = "DB_PASSWORD"
        value = null
        value_source {
          secret_key_ref {
            secret  = "mw-umari-db-password"
            version = "latest"
          }
        }
      }
      env {
        name  = "DB_USER"
        value = var.service_env["moon_whisper_analytics"]["DB_USER"]
      }
      env {
        name  = "NODE_ENV"
        value = var.service_env["moon_whisper_analytics"]["NODE_ENV"]
      }
      env {
        name  = "TRUST_PROXY"
        value = var.service_env["moon_whisper_analytics"]["TRUST_PROXY"]
      }
      env {
        name  = "UMAMI_URL"
        value = var.service_env["moon_whisper_analytics"]["UMAMI_URL"]
      }
      ports {
        container_port = 3000
        name           = "http1"
      }
      resources {
        cpu_idle = true
        limits = {
          cpu    = "1000m"
          memory = "1Gi"
        }
        startup_cpu_boost = true
      }
      startup_probe {
        failure_threshold     = 1
        initial_delay_seconds = 0
        period_seconds        = 240
        timeout_seconds       = 240
        tcp_socket {
          port = 3000
        }
      }
    }
    scaling {
      max_instance_count = 20
      min_instance_count = 0
    }
  }
  traffic {
    percent  = 100
    revision = null
    tag      = null
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_LATEST"
  }

  lifecycle {
    ignore_changes = [
      build_config,
      client,
      client_version,
      template[0].revision,
      template[0].containers[0].image,
      traffic,
    ]
    prevent_destroy = true
  }
}

resource "google_storage_bucket" "solve_for_x_moon_whisper_audio" {
  default_event_based_hold    = false
  deletion_policy             = "DELETE"
  enable_object_retention     = false
  force_destroy               = false
  labels                      = {}
  location                    = "US-CENTRAL1"
  name                        = "solve-for-x-moon-whisper-audio"
  project                     = var.project_id
  public_access_prevention    = "inherited"
  requester_pays              = false
  storage_class               = "STANDARD"
  uniform_bucket_level_access = false
  hierarchical_namespace {
    enabled = false
  }
  soft_delete_policy {
    retention_duration_seconds = 604800
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "google_service_account" "sfx_apphosting_deployer" {
  account_id                   = "sfx-apphosting-deployer"
  create_ignore_already_exists = null
  deletion_policy              = "DELETE"
  description                  = "GitHub OIDC deployer for the canonical SFX web services repository"
  disabled                     = false
  display_name                 = "SFX App Hosting deployer"
  project                      = var.project_id
}

resource "google_storage_bucket" "solve_for_x_core_cloudbuild" {
  default_event_based_hold    = false
  deletion_policy             = "DELETE"
  enable_object_retention     = false
  force_destroy               = false
  labels                      = {}
  location                    = "US"
  name                        = "${var.project_id}_cloudbuild"
  project                     = var.project_id
  public_access_prevention    = "inherited"
  requester_pays              = false
  rpo                         = "DEFAULT"
  storage_class               = "STANDARD"
  uniform_bucket_level_access = false
  hierarchical_namespace {
    enabled = false
  }
  soft_delete_policy {
    retention_duration_seconds = 604800
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "google_sql_database_instance" "solve_for_x_pg" {
  backupdr_backup                                  = null
  database_version                                 = "POSTGRES_18"
  deletion_policy                                  = "DELETE"
  deletion_protection                              = true
  enforce_new_sql_network_architecture             = true
  final_backup_description                         = null
  include_replicas_for_major_version_upgrade       = null
  instance_type                                    = "CLOUD_SQL_INSTANCE"
  maintenance_version                              = "POSTGRES_18_6.R20261013.02_04"
  name                                             = "solve-for-x-pg"
  node_count                                       = 0
  project                                          = var.project_id
  region                                           = "us-central1"
  replica_names                                    = []
  root_password                                    = null # sensitive
  root_password_wo                                 = null
  root_password_wo_version                         = null
  switch_transaction_logs_to_cloud_storage_enabled = null
  replication_cluster {
    failover_dr_replica_name = null
  }
  settings {
    activation_policy                = "ALWAYS"
    auto_upgrade_enabled             = false
    availability_type                = "ZONAL"
    collation                        = null
    connector_enforcement            = "NOT_REQUIRED"
    data_disk_provisioned_iops       = 0
    data_disk_provisioned_throughput = 0
    deletion_protection_enabled      = false
    disk_autoresize                  = false
    disk_autoresize_limit            = 0
    disk_size                        = 10
    disk_type                        = "PD_SSD"
    edition                          = "ENTERPRISE"
    enable_dataplex_integration      = true
    enable_google_ml_integration     = false
    pricing_plan                     = "PER_USE"
    replication_lag_max_seconds      = 31536000
    retain_backups_on_delete         = false
    tier                             = "db-f1-micro"
    time_zone                        = null
    user_labels = {
      firebase-data-connect = "ft"
    }
    backup_configuration {
      binary_log_enabled             = false
      enabled                        = true
      location                       = null
      point_in_time_recovery_enabled = true
      start_time                     = "18:00"
      transaction_log_retention_days = 7
      backup_retention_settings {
        retained_backups = 7
        retention_unit   = "COUNT"
      }
    }
    data_cache_config {
      data_cache_enabled = false
    }
    database_flags {
      name  = "cloudsql.iam_authentication"
      value = "on"
    }
    insights_config {
      enhanced_query_insights_enabled = false
      query_insights_enabled          = true
      query_plans_per_minute          = 5
      query_string_length             = 1024
      record_application_tags         = false
      record_client_address           = false
    }
    ip_configuration {
      allocated_ip_range                            = null
      custom_subject_alternative_names              = []
      enable_private_path_for_google_cloud_services = false
      ipv4_enabled                                  = true
      private_network                               = null
      server_ca_mode                                = "GOOGLE_MANAGED_INTERNAL_CA"
      server_ca_pool                                = null
      ssl_mode                                      = "ALLOW_UNENCRYPTED_AND_ENCRYPTED"
    }
    location_preference {
      follow_gae_application = null
      secondary_zone         = null
      zone                   = "us-central1-a"
    }
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "google_artifact_registry_repository" "moon_whisper_analytics_us_central1" {
  cleanup_policy_dry_run = false
  deletion_policy        = "DELETE"
  description            = null
  format                 = "DOCKER"
  kms_key_name           = null
  labels                 = {}
  location               = "us-central1"
  mode                   = "STANDARD_REPOSITORY"
  project                = var.project_id
  repository_id          = "moon-whisper-analytics"
  vulnerability_scanning_config {
    enablement_config = null
  }
}

resource "google_artifact_registry_repository" "firebaseapphosting_images_us_central1" {
  cleanup_policy_dry_run = false
  deletion_policy        = "DELETE"
  description            = "Firestack managed deployments"
  format                 = "DOCKER"
  kms_key_name           = null
  labels                 = {}
  location               = "us-central1"
  mode                   = "STANDARD_REPOSITORY"
  project                = var.project_id
  repository_id          = "firebaseapphosting-images"
  cleanup_policies {
    action = "DELETE"
    id     = "fah-delete-automatically"
    condition {
      newer_than            = null
      older_than            = "1800s"
      package_name_prefixes = []
      tag_prefixes          = []
      tag_state             = "ANY"
      version_name_prefixes = []
    }
  }
  cleanup_policies {
    action = "KEEP"
    id     = "fah-keep-latest-build"
    most_recent_versions {
      keep_count            = 1
      package_name_prefixes = []
    }
  }
  vulnerability_scanning_config {
    enablement_config = null
  }
}

resource "google_cloud_run_v2_service" "moon_whisper_backend" {
  annotations          = {}
  client               = "gcloud"
  client_version       = "529.0.0"
  custom_audiences     = []
  default_uri_disabled = false
  deletion_policy      = "DELETE"
  deletion_protection  = true
  description          = "scrape endpoints permitAll (prometheus was 401)"
  iap_enabled          = false
  ingress              = "INGRESS_TRAFFIC_ALL"
  invoker_iam_disabled = false
  labels               = {}
  launch_stage         = "GA"
  location             = "us-central1"
  name                 = "moon-whisper-backend"
  project              = var.project_id
  tags                 = null
  scaling {
    manual_instance_count = 0
    max_instance_count    = 20
    min_instance_count    = 0
    scaling_mode          = null
  }
  template {
    annotations                      = {}
    encryption_key                   = null
    execution_environment            = null
    gpu_zonal_redundancy_disabled    = false
    health_check_disabled            = false
    labels                           = {}
    max_instance_request_concurrency = 80
    revision                         = "moon-whisper-backend-00022-koz"
    service_account                  = "${var.project_number}-compute@developer.gserviceaccount.com"
    session_affinity                 = false
    timeout                          = "300s"
    containers {
      args             = []
      base_image_uri   = null
      command          = []
      depends_on       = []
      image            = "us-central1-docker.pkg.dev/${var.project_id}/moon-whisper-backend/backend:65"
      name             = null
      sandbox_launcher = false
      working_dir      = null
      env {
        name  = "APP_AUDIO_SERVER_STORE"
        value = var.service_env["moon_whisper_backend"]["APP_AUDIO_SERVER_STORE"]
      }
      env {
        name  = "APP_BUCKET_PHOTO_STORE"
        value = var.service_env["moon_whisper_backend"]["APP_BUCKET_PHOTO_STORE"]
      }
      env {
        name  = "APP_FEATURES_ACCOUNT_DATA_DELETION"
        value = var.service_env["moon_whisper_backend"]["APP_FEATURES_ACCOUNT_DATA_DELETION"]
      }
      env {
        name  = "APP_FEATURES_AI"
        value = var.service_env["moon_whisper_backend"]["APP_FEATURES_AI"]
      }
      env {
        name  = "APP_FEATURES_DEV_ENDPOINTS"
        value = var.service_env["moon_whisper_backend"]["APP_FEATURES_DEV_ENDPOINTS"]
      }
      env {
        name  = "CLOUD_SQL_INSTANCE_ID"
        value = var.service_env["moon_whisper_backend"]["CLOUD_SQL_INSTANCE_ID"]
      }
      env {
        name  = "FIREBASE_PROJECT_ID"
        value = var.service_env["moon_whisper_backend"]["FIREBASE_PROJECT_ID"]
      }
      env {
        name  = "GEMINI_API_KEY"
        value = null
        value_source {
          secret_key_ref {
            secret  = "mw-gemini-key"
            version = "latest"
          }
        }
      }
      env {
        name  = "GOOGLE_OAUTH_CLIENT_ID"
        value = null
        value_source {
          secret_key_ref {
            secret  = "mw-google-client-id"
            version = "latest"
          }
        }
      }
      env {
        name  = "GOOGLE_OAUTH_CLIENT_SECRET"
        value = null
        value_source {
          secret_key_ref {
            secret  = "mw-google-client-secret"
            version = "latest"
          }
        }
      }
      env {
        name  = "LLM_OPENROUTER_MODEL"
        value = var.service_env["moon_whisper_backend"]["LLM_OPENROUTER_MODEL"]
      }
      env {
        name  = "LLM_PROVIDER"
        value = var.service_env["moon_whisper_backend"]["LLM_PROVIDER"]
      }
      env {
        name  = "OPENROUTER_API_KEY"
        value = null
        value_source {
          secret_key_ref {
            secret  = "mw-openrouter-api-key"
            version = "latest"
          }
        }
      }
      env {
        name  = "REVENUECAT_WEBHOOK_SECRET"
        value = null
        value_source {
          secret_key_ref {
            secret  = "sfx-moon-whisper-revenuecat-webhook-secret"
            version = "latest"
          }
        }
      }
      env {
        name  = "SPRING_DATASOURCE_DRIVER_CLASS_NAME"
        value = var.service_env["moon_whisper_backend"]["SPRING_DATASOURCE_DRIVER_CLASS_NAME"]
      }
      env {
        name  = "SPRING_DATASOURCE_PASSWORD"
        value = null
        value_source {
          secret_key_ref {
            secret  = "mw-db-password"
            version = "latest"
          }
        }
      }
      env {
        name  = "SPRING_DATASOURCE_URL"
        value = var.service_env["moon_whisper_backend"]["SPRING_DATASOURCE_URL"]
      }
      env {
        name  = "SPRING_DATASOURCE_USERNAME"
        value = var.service_env["moon_whisper_backend"]["SPRING_DATASOURCE_USERNAME"]
      }
      env {
        name  = "SPRING_JPA_DATABASE_PLATFORM"
        value = var.service_env["moon_whisper_backend"]["SPRING_JPA_DATABASE_PLATFORM"]
      }
      env {
        name  = "SPRING_JPA_HIBERNATE_DDL_AUTO"
        value = var.service_env["moon_whisper_backend"]["SPRING_JPA_HIBERNATE_DDL_AUTO"]
      }
      env {
        name  = "SPRING_JPA_PROPERTIES_HIBERNATE_JDBC_LOB_NON_CONTEXTUAL_CREATION"
        value = var.service_env["moon_whisper_backend"]["SPRING_JPA_PROPERTIES_HIBERNATE_JDBC_LOB_NON_CONTEXTUAL_CREATION"]
      }
      env {
        name  = "SPRING_PROFILES_ACTIVE"
        value = var.service_env["moon_whisper_backend"]["SPRING_PROFILES_ACTIVE"]
      }
      ports {
        container_port = 8080
        name           = "http1"
      }
      resources {
        cpu_idle = false
        limits = {
          cpu    = "1"
          memory = "1Gi"
        }
        startup_cpu_boost = true
      }
      startup_probe {
        failure_threshold     = 1
        initial_delay_seconds = 0
        period_seconds        = 240
        timeout_seconds       = 240
        tcp_socket {
          port = 8080
        }
      }
      volume_mounts {
        mount_path = "/cloudsql"
        name       = "cloudsql"
        sub_path   = null
      }
    }
    scaling {
      max_instance_count = 20
      min_instance_count = 0
    }
    volumes {
      name = "cloudsql"
      cloud_sql_instance {
        instances = ["${var.project_id}:us-central1:solve-for-x-pg"]
      }
    }
  }
  traffic {
    percent  = 100
    revision = "moon-whisper-backend-00022-koz"
    tag      = null
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "moon-whisper-backend-00020-bub"
    tag      = "mwv2"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "moon-whisper-backend-00022-koz"
    tag      = "mw207"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }

  lifecycle {
    ignore_changes = [
      build_config,
      client,
      client_version,
      template[0].revision,
      template[0].containers[0].image,
      traffic,
    ]
    prevent_destroy = true
  }
}

resource "google_artifact_registry_repository" "moon_whisper_backend_us_central1" {
  cleanup_policy_dry_run = false
  deletion_policy        = "DELETE"
  description            = null
  format                 = "DOCKER"
  kms_key_name           = null
  labels                 = {}
  location               = "us-central1"
  mode                   = "STANDARD_REPOSITORY"
  project                = var.project_id
  repository_id          = "moon-whisper-backend"
  vulnerability_scanning_config {
    enablement_config = null
  }
}

resource "google_storage_bucket" "run_sources_solve_for_x_core_asia_northeast3" {
  default_event_based_hold    = false
  deletion_policy             = "DELETE"
  enable_object_retention     = false
  force_destroy               = false
  labels                      = {}
  location                    = "ASIA-NORTHEAST3"
  name                        = "run-sources-${var.project_id}-asia-northeast3"
  project                     = var.project_id
  public_access_prevention    = "inherited"
  requester_pays              = false
  storage_class               = "STANDARD"
  uniform_bucket_level_access = true
  cors {
    max_age_seconds = 0
    method          = ["GET"]
    origin          = ["https://*.cloud.google.com", "https://*.corp.google.com", "https://*.corp.google.com:*", "https://*.cloud.google", "https://*.byoid.goog"]
    response_header = []
  }
  hierarchical_namespace {
    enabled = false
  }
  soft_delete_policy {
    retention_duration_seconds = 604800
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "google_storage_bucket" "soluni_b2b_backup_sfx" {
  default_event_based_hold    = false
  deletion_policy             = "DELETE"
  enable_object_retention     = false
  force_destroy               = false
  labels                      = {}
  location                    = "ASIA-NORTHEAST3"
  name                        = "soluni-b2b-backup-sfx"
  project                     = var.project_id
  public_access_prevention    = "enforced"
  requester_pays              = false
  storage_class               = "STANDARD"
  uniform_bucket_level_access = true
  hierarchical_namespace {
    enabled = false
  }
  lifecycle_rule {
    action {
      storage_class = null
      type          = "Delete"
    }
    condition {
      age                                     = 30
      created_before                          = null
      custom_time_before                      = null
      days_since_custom_time                  = 0
      days_since_noncurrent_time              = 0
      matches_prefix                          = []
      matches_storage_class                   = []
      matches_suffix                          = []
      noncurrent_time_before                  = null
      num_newer_versions                      = 0
      send_age_if_zero                        = false
      send_days_since_custom_time_if_zero     = false
      send_days_since_noncurrent_time_if_zero = false
      send_num_newer_versions_if_zero         = false
      size_above_bytes                        = 0
      size_below_bytes                        = 0
      with_state                              = "ANY"
    }
  }
  soft_delete_policy {
    retention_duration_seconds = 604800
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "google_cloud_run_v2_service" "sfx_ops" {
  annotations          = {}
  client               = null
  client_version       = null
  custom_audiences     = []
  default_uri_disabled = false
  deletion_policy      = "DELETE"
  deletion_protection  = true
  description          = null
  iap_enabled          = false
  ingress              = "INGRESS_TRAFFIC_ALL"
  invoker_iam_disabled = false
  labels               = {}
  launch_stage         = "GA"
  location             = "us-central1"
  name                 = "sfx-ops"
  project              = var.project_id
  tags                 = null
  scaling {
    manual_instance_count = 0
    max_instance_count    = 20
    min_instance_count    = 0
    scaling_mode          = null
  }
  template {
    annotations                      = {}
    encryption_key                   = null
    execution_environment            = "EXECUTION_ENVIRONMENT_GEN1"
    gpu_zonal_redundancy_disabled    = false
    health_check_disabled            = false
    labels                           = {}
    max_instance_request_concurrency = 80
    revision                         = "sfx-ops-build-2026-11-23-002"
    service_account                  = "firebase-app-hosting-compute@${var.project_id}.iam.gserviceaccount.com"
    session_affinity                 = false
    timeout                          = "300s"
    containers {
      args             = []
      base_image_uri   = null
      command          = []
      depends_on       = []
      image            = "us-central1-docker.pkg.dev/${var.project_id}/firebaseapphosting-images/sfx-ops:build-2026-11-23-002"
      name             = "app"
      sandbox_launcher = false
      working_dir      = null
      env {
        name  = "AGENT_HARNESS_CLAUDE_VERIFIED"
        value = var.service_env["sfx_ops"]["AGENT_HARNESS_CLAUDE_VERIFIED"]
      }
      env {
        name  = "AGENT_HARNESS_EXECUTION_ENABLED"
        value = var.service_env["sfx_ops"]["AGENT_HARNESS_EXECUTION_ENABLED"]
      }
      env {
        name  = "AGENT_RELAY_TOKEN"
        value = null
        value_source {
          secret_key_ref {
            secret  = "projects/${var.project_number}/secrets/sfx-agent-relay-token"
            version = "1"
          }
        }
      }
      env {
        name  = "BROWSER_SYNC_INGEST_TOKEN"
        value = null
        value_source {
          secret_key_ref {
            secret  = "projects/${var.project_number}/secrets/sfx-browser-sync-ingest-token"
            version = "2"
          }
        }
      }
      env {
        name  = "CLOUD_SQL_CONNECTION_NAME"
        value = var.service_env["sfx_ops"]["CLOUD_SQL_CONNECTION_NAME"]
      }
      env {
        name  = "CLOUD_SQL_IP_TYPE"
        value = var.service_env["sfx_ops"]["CLOUD_SQL_IP_TYPE"]
      }
      env {
        name  = "COMPANY_REGISTRY_SHEET_ID"
        value = var.service_env["sfx_ops"]["COMPANY_REGISTRY_SHEET_ID"]
      }
      env {
        name  = "DATABASE_URL"
        value = null
        value_source {
          secret_key_ref {
            secret  = "projects/${var.project_number}/secrets/sfx-database-url"
            version = "1"
          }
        }
      }
      env {
        name = "FIREBASE_CONFIG"
        value = jsonencode({
          databaseURL   = ""
          projectId     = "${var.project_id}"
          storageBucket = "${var.project_id}.firebasestorage.app"
        })
      }
      env {
        name  = "GA4_PROPERTY_ID"
        value = var.service_env["sfx_ops"]["GA4_PROPERTY_ID"]
      }
      env {
        name  = "GMAIL_DOMAIN_DELEGATION_CREDENTIAL"
        value = null
        value_source {
          secret_key_ref {
            secret  = "projects/${var.project_number}/secrets/sfx-gmail-domain-delegation"
            version = "1"
          }
        }
      }
      env {
        name  = "GMAIL_SENDER"
        value = var.service_env["sfx_ops"]["GMAIL_SENDER"]
      }
      env {
        name  = "NEXT_PUBLIC_FIREBASE_API_KEY"
        value = var.service_env["sfx_ops"]["NEXT_PUBLIC_FIREBASE_API_KEY"]
      }
      env {
        name  = "NEXT_PUBLIC_FIREBASE_APP_ID"
        value = var.service_env["sfx_ops"]["NEXT_PUBLIC_FIREBASE_APP_ID"]
      }
      env {
        name  = "NEXT_PUBLIC_FIREBASE_AUTH_DOMAIN"
        value = var.service_env["sfx_ops"]["NEXT_PUBLIC_FIREBASE_AUTH_DOMAIN"]
      }
      env {
        name  = "NEXT_PUBLIC_FIREBASE_MEASUREMENT_ID"
        value = var.service_env["sfx_ops"]["NEXT_PUBLIC_FIREBASE_MEASUREMENT_ID"]
      }
      env {
        name  = "NEXT_PUBLIC_FIREBASE_MESSAGING_SENDER_ID"
        value = var.service_env["sfx_ops"]["NEXT_PUBLIC_FIREBASE_MESSAGING_SENDER_ID"]
      }
      env {
        name  = "NEXT_PUBLIC_FIREBASE_PROJECT_ID"
        value = var.service_env["sfx_ops"]["NEXT_PUBLIC_FIREBASE_PROJECT_ID"]
      }
      env {
        name  = "NEXT_PUBLIC_FIREBASE_STORAGE_BUCKET"
        value = var.service_env["sfx_ops"]["NEXT_PUBLIC_FIREBASE_STORAGE_BUCKET"]
      }
      env {
        name  = "NEXT_PUBLIC_INTAKE_API_ORIGIN"
        value = var.service_env["sfx_ops"]["NEXT_PUBLIC_INTAKE_API_ORIGIN"]
      }
      env {
        name  = "PUBLIC_CUSTOMER_APP_ORIGIN"
        value = var.service_env["sfx_ops"]["PUBLIC_CUSTOMER_APP_ORIGIN"]
      }
      env {
        name  = "PUBLIC_STATUS_ORIGIN"
        value = var.service_env["sfx_ops"]["PUBLIC_STATUS_ORIGIN"]
      }
      env {
        name  = "SFX_ALLOW_LOCAL_INTAKE_FALLBACK"
        value = var.service_env["sfx_ops"]["SFX_ALLOW_LOCAL_INTAKE_FALLBACK"]
      }
      env {
        name  = "SFX_BREAK_GLASS_ADMIN_EMAIL"
        value = var.service_env["sfx_ops"]["SFX_BREAK_GLASS_ADMIN_EMAIL"]
      }
      env {
        name  = "SFX_BREAK_GLASS_ADMIN_EXPIRES_AT"
        value = var.service_env["sfx_ops"]["SFX_BREAK_GLASS_ADMIN_EXPIRES_AT"]
      }
      env {
        name  = "SFX_CUSTOMER_ALLOWED_ORIGINS"
        value = var.service_env["sfx_ops"]["SFX_CUSTOMER_ALLOWED_ORIGINS"]
      }
      env {
        name  = "SFX_CUSTOMER_PORTAL_ID_SECRET"
        value = null
        value_source {
          secret_key_ref {
            secret  = "projects/${var.project_number}/secrets/sfx-customer-portal-id-secret"
            version = "1"
          }
        }
      }
      env {
        name  = "SFX_DRIVE_FOLDER_ID"
        value = var.service_env["sfx_ops"]["SFX_DRIVE_FOLDER_ID"]
      }
      env {
        name  = "SFX_GITHUB_AUTOMATION_TOKEN"
        value = null
        value_source {
          secret_key_ref {
            secret  = "projects/${var.project_number}/secrets/sfx-github-automation-token"
            version = "1"
          }
        }
      }
      env {
        name  = "SFX_PRIMARY_ADMIN_EMAIL"
        value = var.service_env["sfx_ops"]["SFX_PRIMARY_ADMIN_EMAIL"]
      }
      env {
        name  = "SFX_SCHEDULER_TOKEN"
        value = null
        value_source {
          secret_key_ref {
            secret  = "projects/${var.project_number}/secrets/sfx-scheduler-token"
            version = "2"
          }
        }
      }
      env {
        name  = "SFX_SOURCE_COMMIT"
        value = var.service_env["sfx_ops"]["SFX_SOURCE_COMMIT"]
      }
      env {
        name  = "SFX_SURFACE"
        value = var.service_env["sfx_ops"]["SFX_SURFACE"]
      }
      ports {
        container_port = 8080
        name           = "http1"
      }
      resources {
        cpu_idle = true
        limits = {
          cpu    = "1.00"
          memory = "512Mi"
        }
        startup_cpu_boost = true
      }
      startup_probe {
        failure_threshold     = 1
        initial_delay_seconds = 0
        period_seconds        = 240
        timeout_seconds       = 240
        tcp_socket {
          port = 8080
        }
      }
    }
    scaling {
      max_instance_count = 3
      min_instance_count = 0
    }
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-14-002"
    tag      = "t-521927247"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-14-003"
    tag      = "t-521927246"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-14-004"
    tag      = "t-521927241"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-14-005"
    tag      = "t-521927240"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-15-002"
    tag      = "t-876671986"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-15-003"
    tag      = "t-876671987"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-15-004"
    tag      = "t-876671988"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-17-001"
    tag      = "t-1750606271"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-17-002"
    tag      = "t-1750606268"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-19-002"
    tag      = "t-810901758"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-19-003"
    tag      = "t-810901759"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-19-005"
    tag      = "t-810901753"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-19-006"
    tag      = "t-810901754"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-19-007"
    tag      = "t-810901755"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-19-008"
    tag      = "t-810901748"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-19-009"
    tag      = "t-810901749"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-19-010"
    tag      = "t-827679343"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-19-011"
    tag      = "t-827679342"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-19-012"
    tag      = "t-827679341"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-19-013"
    tag      = "t-827679340"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-21-001"
    tag      = "t-2508618628"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-21-002"
    tag      = "t-2508618631"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-21-003"
    tag      = "t-2508618630"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-22-001"
    tag      = "t-143569911"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-22-002"
    tag      = "t-143569908"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-22-003"
    tag      = "t-143569909"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-23-001"
    tag      = "t-909106042"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-23-002"
    tag      = "t-909106041"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-23-003"
    tag      = "t-909106040"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-23-004"
    tag      = "t-909106047"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-24-001"
    tag      = "t-957928749"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-28-001"
    tag      = "t-3383411361"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-28-002"
    tag      = "t-3383411362"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-28-003"
    tag      = "t-3383411363"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-29-001"
    tag      = "t-4017030972"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-29-003"
    tag      = "t-4017030974"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-29-004"
    tag      = "t-4017030969"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-29-005"
    tag      = "t-4017030968"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-29-006"
    tag      = "t-4017030971"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-29-007"
    tag      = "t-4017030970"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-29-008"
    tag      = "t-4017030965"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-29-009"
    tag      = "t-4017030964"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-29-010"
    tag      = "t-4000253258"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-29-011"
    tag      = "t-4000253259"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-29-013"
    tag      = "t-4000253257"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-29-014"
    tag      = "t-4000253262"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-30-001"
    tag      = "t-3203565098"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-30-002"
    tag      = "t-3203565097"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-30-003"
    tag      = "t-3203565096"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-30-004"
    tag      = "t-3203565103"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-31-001"
    tag      = "t-3617885159"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-31-002"
    tag      = "t-3617885156"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-31-003"
    tag      = "t-3617885157"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-31-004"
    tag      = "t-3617885154"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-31-005"
    tag      = "t-3617885155"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-31-006"
    tag      = "t-3617885152"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-07-31-007"
    tag      = "t-3617885153"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-08-02-001"
    tag      = "t-701761040"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-08-02-002"
    tag      = "t-701761043"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-08-02-003"
    tag      = "t-701761042"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-08-02-004"
    tag      = "t-701761045"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-08-02-005"
    tag      = "t-701761044"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-08-02-006"
    tag      = "t-701761047"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-08-07-002"
    tag      = "t-595993298"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-08-07-003"
    tag      = "t-595993299"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-08-07-004"
    tag      = "t-595993300"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-08-18-002"
    tag      = "t-3265341678"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-08-18-003"
    tag      = "t-3265341679"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-08-18-004"
    tag      = "t-3265341672"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-08-18-005"
    tag      = "t-3265341673"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-08-18-006"
    tag      = "t-3265341674"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-08-18-008"
    tag      = "t-3265341668"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-08-18-009"
    tag      = "t-3265341669"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-08-18-010"
    tag      = "t-3282119263"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-08-18-011"
    tag      = "t-3282119262"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-08-18-012"
    tag      = "t-3282119261"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-08-25-001"
    tag      = "t-592976245"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-08-25-002"
    tag      = "t-592976246"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-08-25-003"
    tag      = "t-592976247"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-08-25-004"
    tag      = "t-592976240"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-08-25-005"
    tag      = "t-592976241"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-08-25-006"
    tag      = "t-592976242"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-08-25-007"
    tag      = "t-592976243"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-08-28-001"
    tag      = "t-2521572500"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-09-01-001"
    tag      = "t-3877127780"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-09-01-002"
    tag      = "t-3877127783"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-09-01-003"
    tag      = "t-3877127782"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-09-02-001"
    tag      = "t-1279010263"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-09-28-001"
    tag      = "t-176368567"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-09-29-001"
    tag      = "t-941904698"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-02-001"
    tag      = "t-1264670365"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-02-002"
    tag      = "t-1264670366"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-05-001"
    tag      = "t-35991466"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-06-001"
    tag      = "t-2739412889"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-06-002"
    tag      = "t-2739412890"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-06-003"
    tag      = "t-2739412891"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-06-004"
    tag      = "t-2739412892"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-06-005"
    tag      = "t-2739412893"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-06-006"
    tag      = "t-2739412894"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-07-001"
    tag      = "t-2815360372"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-08-001"
    tag      = "t-1925054051"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-08-002"
    tag      = "t-1925054048"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-08-003"
    tag      = "t-1925054049"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-08-004"
    tag      = "t-1925054054"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-08-005"
    tag      = "t-1925054055"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-08-006"
    tag      = "t-1925054052"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-09-001"
    tag      = "t-548277766"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-09-002"
    tag      = "t-548277765"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-09-003"
    tag      = "t-548277764"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-09-004"
    tag      = "t-548277763"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-09-005"
    tag      = "t-548277762"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-09-006"
    tag      = "t-548277761"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-09-007"
    tag      = "t-548277760"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-10-001"
    tag      = "t-1562579724"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-10-002"
    tag      = "t-1562579727"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-11-001"
    tag      = "t-1917324465"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-12-001"
    tag      = "t-1840054786"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-12-002"
    tag      = "t-1840054785"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-12-003"
    tag      = "t-1840054784"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-12-004"
    tag      = "t-1840054791"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-13-001"
    tag      = "t-2791258751"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-14-001"
    tag      = "t-87837296"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-15-001"
    tag      = "t-3621183093"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-15-002"
    tag      = "t-3621183094"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-19-001"
    tag      = "t-3326296761"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-19-002"
    tag      = "t-3326296762"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-19-003"
    tag      = "t-3326296763"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-19-004"
    tag      = "t-3326296764"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-19-005"
    tag      = "t-3326296765"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-19-006"
    tag      = "t-3326296766"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-19-007"
    tag      = "t-3326296767"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-20-001"
    tag      = "t-3980387237"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-20-002"
    tag      = "t-3980387238"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-20-003"
    tag      = "t-3980387239"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-20-004"
    tag      = "t-3980387232"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-26-001"
    tag      = "t-811538863"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-26-002"
    tag      = "t-811538860"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-26-003"
    tag      = "t-811538861"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-26-004"
    tag      = "t-811538858"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-26-005"
    tag      = "t-811538859"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-26-006"
    tag      = "t-811538856"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-26-007"
    tag      = "t-811538857"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-26-008"
    tag      = "t-811538854"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-26-009"
    tag      = "t-811538855"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-26-010"
    tag      = "t-828316417"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-26-011"
    tag      = "t-828316416"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-26-012"
    tag      = "t-828316419"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-26-013"
    tag      = "t-828316418"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-27-001"
    tag      = "t-1040191218"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-27-002"
    tag      = "t-1040191217"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-29-001"
    tag      = "t-4216841000"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-29-002"
    tag      = "t-4216841003"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-30-001"
    tag      = "t-461536582"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-30-002"
    tag      = "t-461536581"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-30-003"
    tag      = "t-461536580"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-30-004"
    tag      = "t-461536579"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-30-005"
    tag      = "t-461536578"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-30-006"
    tag      = "t-461536577"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-30-007"
    tag      = "t-461536576"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-10-30-008"
    tag      = "t-461536591"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-11-02-001"
    tag      = "t-3549411894"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-11-02-002"
    tag      = "t-3549411893"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 0
    revision = "sfx-ops-build-2026-11-23-001"
    tag      = "t-37241129"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }
  traffic {
    percent  = 100
    revision = "sfx-ops-build-2026-11-23-002"
    tag      = "t-37241130"
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
  }

  lifecycle {
    ignore_changes = [
      build_config,
      client,
      client_version,
      template[0].revision,
      template[0].containers[0].image,
      traffic,
    ]
    prevent_destroy = true
  }
}
