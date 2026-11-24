import {
  to = google_cloud_run_v2_service.moon_whisper_analytics
  id = "projects/${var.project_id}/locations/us-central1/services/moon-whisper-analytics"
}

import {
  to = google_cloud_run_v2_service.moon_whisper_backend
  id = "projects/${var.project_id}/locations/us-central1/services/moon-whisper-backend"
}

import {
  to = google_cloud_run_v2_service.sfx_ops
  id = "projects/${var.project_id}/locations/us-central1/services/sfx-ops"
}

import {
  to = google_cloud_run_v2_service.soluni_mail_relay
  id = "projects/${var.project_id}/locations/asia-northeast3/services/soluni-mail-relay"
}

import {
  to = google_sql_database_instance.solve_for_x_pg
  id = "projects/${var.project_id}/instances/solve-for-x-pg"
}

import {
  to = google_service_account.sfx_db_migrator
  id = "projects/${var.project_id}/serviceAccounts/sfx-db-migrator@${var.project_id}.iam.gserviceaccount.com"
}

import {
  to = google_service_account.sfx_report_sender
  id = "projects/${var.project_id}/serviceAccounts/sfx-report-sender@${var.project_id}.iam.gserviceaccount.com"
}

import {
  to = google_service_account.sfx_apphosting_deployer
  id = "projects/${var.project_id}/serviceAccounts/sfx-apphosting-deployer@${var.project_id}.iam.gserviceaccount.com"
}

import {
  to = google_service_account.google_play_deployer
  id = "projects/${var.project_id}/serviceAccounts/google-play-deployer@${var.project_id}.iam.gserviceaccount.com"
}

import {
  to = google_service_account.sfx_read_gateway
  id = "projects/${var.project_id}/serviceAccounts/sfx-read-gateway@${var.project_id}.iam.gserviceaccount.com"
}

import {
  to = google_service_account.sfx_gmail_sender
  id = "projects/${var.project_id}/serviceAccounts/sfx-gmail-sender@${var.project_id}.iam.gserviceaccount.com"
}

import {
  to = google_service_account.soluni_b2b_backup
  id = "projects/${var.project_id}/serviceAccounts/soluni-b2b-backup@${var.project_id}.iam.gserviceaccount.com"
}

import {
  to = google_artifact_registry_repository.cloud_run_source_deploy_asia_northeast3
  id = "projects/${var.project_id}/locations/asia-northeast3/repositories/cloud-run-source-deploy"
}

import {
  to = google_artifact_registry_repository.gcr_io_us
  id = "projects/${var.project_id}/locations/us/repositories/gcr.io"
}

import {
  to = google_artifact_registry_repository.firebaseapphosting_images_us_central1
  id = "projects/${var.project_id}/locations/us-central1/repositories/firebaseapphosting-images"
}

import {
  to = google_artifact_registry_repository.moon_whisper_analytics_us_central1
  id = "projects/${var.project_id}/locations/us-central1/repositories/moon-whisper-analytics"
}

import {
  to = google_artifact_registry_repository.moon_whisper_backend_us_central1
  id = "projects/${var.project_id}/locations/us-central1/repositories/moon-whisper-backend"
}

import {
  to = google_storage_bucket.global_cloudbuild_logs
  id = "${var.project_number}-global-cloudbuild-logs"
}

import {
  to = google_storage_bucket.firebaseapphosting_sources_us_central1
  id = "firebaseapphosting-sources-${var.project_number}-us-central1"
}

import {
  to = google_storage_bucket.run_sources_solve_for_x_core_asia_northeast3
  id = "run-sources-${var.project_id}-asia-northeast3"
}

import {
  to = google_storage_bucket.soluni_b2b_backup_sfx
  id = "soluni-b2b-backup-sfx"
}

import {
  to = google_storage_bucket.solve_for_x_core_cloudbuild
  id = "${var.project_id}_cloudbuild"
}

import {
  to = google_storage_bucket.solve_for_x_moon_whisper_audio
  id = "solve-for-x-moon-whisper-audio"
}
