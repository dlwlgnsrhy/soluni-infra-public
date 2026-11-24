# 0001. A paid Kubernetes cluster is turned on only for a written need

- Status: **Decided** (2026-11-24). Local cluster only for now; no paid cluster yet.
- Each paid session needs its own line in the session log below before it starts.

## Context

- The live services run on Google Cloud Run and Cloud SQL. They are under Terraform with zero plan diff.
- A cluster left on for two weeks costs about USD 39 (two spot nodes, Seoul, Google price list 2026-11-23). Most of those hours nobody would use it.
- A local cluster (Docker Desktop, Kubernetes v1.34) is already running on the workstation and costs nothing.

## Decision

1. No always-on paid cluster.
2. Everything that can be built and practised locally is done locally first: manifests, metrics, autoscaling, rollout and rollback, failure drills.
3. A paid cluster is created only when all of these are true:
   - the local checklist is complete and committed;
   - the session has one written purpose that the local cluster cannot serve (a real load balancer and node pool, spot node reclaim, a GPU measurement);
   - the session has an hour limit and a cost limit, and a budget alert exists;
   - the cluster is created and destroyed by Terraform in the same session.
4. Production stays on Cloud Run and is not migrated to a cluster.

## Why production is not migrated

- Cloud Run scales to zero; the same services on a cluster would cost more at the current traffic.
- The apps depend on Firebase (sign-in, push, hosting), which stays on Google Cloud either way.
- A migration without a business reason adds risk and gives users nothing.

## Session log

| Date | Purpose (what local cannot do) | Hour limit | Cost limit | Actual cost | Result | Destroyed |
|---|---|---|---|---|---|---|
