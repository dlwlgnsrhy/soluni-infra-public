"""Write a public-ready copy of gcp/ into another folder.

What it removes or moves out:
- resources that belong to a client contract (dropped, with their import blocks)
- the project id and project number (-> var.project_id, var.project_number)
- every plain environment value of every Cloud Run service (-> var.service_env, real values go to private.auto.tfvars, which git ignores)
- image digests and build source paths (deploy-owned, already under ignore_changes)
The output is checked at the end: the run fails if an e-mail address, an IP address, the project id or number, or a digest is left in a tracked file.

Usage: python3 make_public.py <out_dir> --project-number <n> [--drop <substring> ...]
"""
import argparse, json, os, re, shutil, sys

ap = argparse.ArgumentParser()
ap.add_argument("out")
ap.add_argument("--project-number", required=True)
ap.add_argument("--drop", action="append", default=[])
a = ap.parse_args()
ap_src = [d for d in (os.path.join(os.path.dirname(os.path.abspath(__file__)), x) for x in ("gcp", "../gcp")) if os.path.isdir(d)]
SRC = ap_src[0]  # gcp/ next to this script, or one level up
OUT = os.path.join(a.out, "gcp")
os.makedirs(OUT, exist_ok=True)
PID = re.search(r'default\s*=\s*"([^"]+)"', open(f"{SRC}/variables.tf").read()).group(1)
NUM = a.project_number

def label(l):
    l = re.sub(r"_?%s_?" % NUM, "_", l).strip("_")
    return re.sub(r"^r_", "", l)

def interp(t):
    t = re.sub(r'^(\s*project\s*=\s*)"%s"' % re.escape(PID), r"\1var.project_id", t, flags=re.M)
    return t.replace(PID, "${var.project_id}").replace(NUM, "${var.project_number}")

main = open(f"{SRC}/main.tf", encoding="utf-8").read()
main = re.sub(r"^# (__generated__|Please review)[^\n]*\n", "", main, flags=re.M)
blocks = re.split(r"\n(?=resource \")", "\n" + main)
head, blocks = blocks[0], blocks[1:]
env, kept, dropped, out = {}, [], [], []
for b in blocks:
    m = re.search(r'^resource "(\w+)" "(\w+)" \{', b, flags=re.M)
    kind, lab = m.group(1), m.group(2)
    if any(d in lab for d in a.drop):
        dropped.append(f"{kind}.{lab}")
        continue
    new = label(lab)
    b = b.replace(f'"{kind}" "{lab}"', f'"{kind}" "{new}"', 1)
    if kind == "google_cloud_run_v2_service":
        vals = env.setdefault(new, {})
        def repl(mm):
            pre, ind, name, val = mm.groups()
            if name in vals and vals[name] != val:
                sys.exit(f"duplicate env {name} in {new}")
            vals[name] = val
            return f'{pre}{ind}name  = "{name}"\n{ind}value = var.service_env["{new}"]["{name}"]\n'
        b = re.sub(r'(env \{\n)(\s+)name  = "([^"]+)"\n\s+value = "((?:[^"\\]|\\.)*)"\n', repl, b)
        b = re.sub(r'(image\s*=\s*"[^"@]+)@sha256:[0-9a-f]+"', r'\1"', b)
        b = re.sub(r'(source_location\s*=\s*"gs://[^"]*?/services/[^/"]+/)[^"]*"', r'\1source.zip"', b)
    kept.append(f"{kind}.{new}")
    out.append(interp(b))
open(f"{OUT}/main.tf", "w", encoding="utf-8").write("\n".join(x.strip("\n") + "\n" for x in out))

imps = re.split(r"\n(?=import \{)", open(f"{SRC}/imports.tf", encoding="utf-8").read())
keep_i = []
for i in imps:
    m = re.search(r"to = (\w+)\.(\w+)", i)
    if not m or any(d in m.group(2) for d in a.drop):
        continue
    keep_i.append(interp(i.replace(f"{m.group(1)}.{m.group(2)}", f"{m.group(1)}.{label(m.group(2))}")).strip() + "\n")
open(f"{OUT}/imports.tf", "w", encoding="utf-8").write("\n".join(keep_i))

open(f"{OUT}/variables.tf", "w").write('''variable "project_id" {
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
''')
shutil.copy(f"{SRC}/versions.tf", f"{OUT}/versions.tf")
shutil.copy(f"{SRC}/.terraform.lock.hcl", f"{OUT}/.terraform.lock.hcl")
def hcl(v): return json.dumps(v, ensure_ascii=False)
def tfvars(real):
    t = f'project_id     = {hcl(PID if real else "your-project-id")}\nproject_number = {hcl(NUM if real else "000000000000")}\n\nservice_env = {{\n'
    for s, kv in env.items():
        t += f"  {s} = {{\n" + "".join(f"    {k} = {hcl(v if real else '')}\n" for k, v in kv.items()) + "  }\n"
    return t + "}\n"
open(f"{OUT}/private.auto.tfvars", "w", encoding="utf-8").write(tfvars(True))
open(f"{OUT}/example.tfvars", "w", encoding="utf-8").write("# Copy to private.auto.tfvars (ignored by git) and fill in.\n" + tfvars(False))

# leak check on everything git would track
bad = []
for f in ["main.tf", "imports.tf", "variables.tf", "versions.tf", "example.tfvars"]:
    t = open(f"{OUT}/{f}", encoding="utf-8").read()
    for name, rx in [("project id", re.escape(PID)), ("project number", NUM), ("digest", r"sha256:[0-9a-f]{12,}"),
                     ("ip", r"\b\d{1,3}(?:\.\d{1,3}){3}\b"), ("e-mail", r"[\w.+-]+@(?!\$\{var\.project_id\}\.iam\.gserviceaccount\.com|developer\.gserviceaccount\.com)[\w.-]+\.\w+")]:
        n = len(re.findall(rx, t))
        if n: bad.append(f"{f}: {name} x{n}")
print(json.dumps({"kept": len(kept), "dropped": dropped, "env_values_moved": sum(len(v) for v in env.values()), "services": {k: len(v) for k, v in env.items()}, "leaks": bad}, ensure_ascii=False, indent=1))
sys.exit(1 if bad else 0)
