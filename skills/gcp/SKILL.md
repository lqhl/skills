---
name: gcp
description: >-
  Manage Google Cloud Platform (GCP) projects, APIs, Cloud Run services,
  billing account links, and resource audits via `gcloud`. Use when checking
  active GCP resources, deploying lightweight Cloud Run services, verifying
  Gemini API / Vertex AI setup, inspecting project or billing bindings, or
  preventing unexpected GCP charges.
---

# Google Cloud Operator (`gcloud`)

Operate Google Cloud projects safely via `gcloud`, optimizing for personal developer credits (e.g., Google Developer Program $10/month credit) and avoiding billing surprises.

## Prerequisites & Context Check

Always inspect the active account, default project, and billing state before mutating anything:

```bash
gcloud auth list
gcloud config list --format="text(core.account,core.project,compute.region)"
gcloud billing accounts list --format="table(name,displayName,open,currencyCode)"
```

- If `gcloud` is not logged in on a headless/SSH machine, instruct the user to run:
  ```bash
  gcloud auth login --no-launch-browser
  ```
- Pass `--quiet` on read/audit commands so `gcloud` never hangs waiting for interactive `(y/N)` prompts (e.g., when an API is disabled).

## Resource & Cost Audit

To check whether any billable resources are currently running in the active project:

```bash
PROJECT=$(gcloud config get-value project)
gcloud services list --enabled --project="$PROJECT" --format="table(config.name,config.title)"
gcloud compute instances list --project="$PROJECT" --quiet
gcloud compute disks list --project="$PROJECT" --quiet
gcloud compute addresses list --project="$PROJECT" --quiet
gcloud storage buckets list --project="$PROJECT" --quiet
```

Check which projects are linked to a billing account:

```bash
gcloud billing projects list --billing-account=<ACCOUNT_ID>
```

> Note: `gcloud` and the Cloud Billing API do **not** expose promotional credit balances or refund triggers. Direct the user to `https://console.cloud.google.com/billing/<ACCOUNT_ID>/credits` and `/budgets` in the browser for credit balances, budget alerts, or closing a billing account.

## Best-Value Usage Patterns ($10/mo Credit)

1. **Gemini API / Vertex AI**: Verify `generativelanguage.googleapis.com` (or `aiplatform.googleapis.com`) is enabled on the project linked to the credited billing account.
2. **Cloud Run (preferred over VMs for small services)**: Scales to zero when idle, generous free tier, automatic HTTPS—ideal for webhooks, bots, and lightweight APIs.
3. **Ephemeral Compute**: If a temporary VM is needed, pick a cheap region (`us-central1`), use `--network-tier=STANDARD`, and delete both the instance and any unattached disks/static IPs immediately after use.

## Safety Guardrails (Mandatory)

- **Never provision long-running billable resources** (Compute Engine VMs, static external IPs, Cloud SQL, NAT gateways, Load Balancers) without explicit user approval and an upfront monthly cost estimate.
- **Never recommend or deploy high-egress proxy/relay servers on GCP**: Internet egress is billed per GB (~$0.085/GB Standard, ~$0.12/GB Premium, ~$0.20–$0.23/GB to mainland China) and rapidly exhausts small credits.
- **Confirm before destructive or IAM/billing changes**: Project deletion, billing relinking (`gcloud billing projects link`), or IAM role removals require explicit user confirmation.
- **Never commit or echo service account keys or OAuth tokens.**
