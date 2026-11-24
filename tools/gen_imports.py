"""Build imports.tf from the live GCP inventory (read-only gcloud calls). Usage: python3 tools/gen_imports.py <project-id> > gcp/imports.tf"""
import json, subprocess, sys
P = sys.argv[1]  # project id

def g(args):
    r = subprocess.run(["gcloud"] + args + ["--project", P, "--format=json"], capture_output=True, text=True)
    if r.returncode != 0:
        sys.stderr.write(f"gcloud {' '.join(args)} failed: {r.stderr[:200]}\n")
        return []
    return json.loads(r.stdout or "[]")

def tf(s):
    s = s.replace("-", "_").replace(".", "_")
    return s if not s[0].isdigit() else "r_" + s

out = []
def imp(kind, name, rid):
    out.append(f'import {{\n  to = {kind}.{tf(name)}\n  id = "{rid}"\n}}\n')

for s in g(["run", "services", "list"]):
    n = s["metadata"]["name"]; loc = s["metadata"]["labels"]["cloud.googleapis.com/location"]
    imp("google_cloud_run_v2_service", n, f"projects/{P}/locations/{loc}/services/{n}")
for s in g(["sql", "instances", "list"]):
    imp("google_sql_database_instance", s["name"], f"projects/{P}/instances/{s['name']}")
for s in g(["iam", "service-accounts", "list"]):
    e = s["email"]; n = e.split("@")[0]
    if n[0].isdigit() or "firebase" in n:
        continue  # Google-managed defaults stay out of code
    imp("google_service_account", n, f"projects/{P}/serviceAccounts/{e}")
for s in g(["artifacts", "repositories", "list", "--location=all"]):
    full = s["name"]; parts = full.split("/")
    imp("google_artifact_registry_repository", parts[-1] + "_" + parts[3], full)
for s in g(["storage", "buckets", "list"]):
    imp("google_storage_bucket", s["name"], s["name"])
print("\n".join(out))
