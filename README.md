# soluni-infra

Infrastructure code for the services Soluni runs on Google Cloud. The services were first created by hand and by deploy scripts; this repository brings them under Terraform without changing them.

This is the public copy. Account-specific values are not in it: the project id and number are variables, every plain environment value lives in a git-ignored `private.auto.tfvars`, and resources that belong to a client contract are left out.

## What is under Terraform

`gcp/` describes 23 live resources in one project, each with an `import` block. Against the live project, a fresh `terraform plan` reports `23 to import, 0 to add, 0 to change, 0 to destroy` (checked 2026-11-24).

| Kind | Count | Notes |
|---|---|---|
| Cloud Run services | 4 | two regions (Seoul, us-central1); secrets are Secret Manager references only |
| Cloud SQL (PostgreSQL) | 1 | `prevent_destroy` |
| Service accounts | 7 | custom accounts only; Google-managed defaults are left out |
| Artifact Registry repositories | 5 | |
| Cloud Storage buckets | 6 | `prevent_destroy` on all |

## How it was done

1. `tools/gen_imports.py` lists live resources with read-only `gcloud` calls and writes `gcp/imports.tf`.
2. `terraform plan -generate-config-out` wrote the first configuration.
3. Two generator problems were fixed by hand: an unspecified enum (`server_certificate_rotation_mode`) and empty `read_pool_auto_scale_config` blocks that fail validation.
4. `prevent_destroy` was added to databases, buckets and services.
5. The import was applied only after the plan showed zero adds, changes and destroys.

## Drift found the next day

One day after the import, `terraform plan` showed 4 resources to change. Other work had deployed new revisions of three Cloud Run services and added a 30-day delete rule to the backup bucket.

- Deploys own the image, the revision name and the traffic split. Those attributes are under `ignore_changes` on every Cloud Run service, so a normal deploy no longer shows up as drift.
- Real configuration changes (environment of one service, the bucket lifecycle rule) were brought into the code by re-importing those two resources from the live state.
- After the fix the plan was back to "No changes".

## How the public copy is made

`tools/make_public.py` rewrites the private configuration: it drops the client-contract resources, turns the project id and number into variables, moves plain environment values into `var.service_env`, strips image digests and build source paths, and then fails if an e-mail address, an IP address, the project id or number, or a digest is left in a tracked file.

## Use

```
cp gcp/example.tfvars gcp/private.auto.tfvars   # fill in; git ignores it
cd gcp && terraform init && terraform plan
```

## Not done yet

- State is local and ignored by git. Remote state (a versioned bucket with locking) comes next.
- IAM bindings, Secret Manager secrets, Cloud Build triggers and monitoring are not imported.
- No change has been made *through* Terraform yet. The first one will be uptime checks and alert policies.

## Who wrote what

The import and the scripts were written by a coding agent that I directed. I decide what is imported and review every plan before apply.
