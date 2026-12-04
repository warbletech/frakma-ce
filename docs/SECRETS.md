# Secrets and credentials

Do not commit passwords, tokens, subscription IDs or cloud project IDs. This repository uses empty values, `existingSecret` references and environment variables instead.

## Generate a password and create a Kubernetes Secret

```bash
# Example: Postgres password for the Airflow chart
kubectl create namespace airflow --dry-run=client -o yaml | kubectl apply -f -
kubectl -n airflow create secret generic airflow-postgres \
  --from-literal=password="$(openssl rand -base64 32)"

# Example: Airflow admin user
kubectl -n airflow create secret generic airflow-admin \
  --from-literal=password="$(openssl rand -base64 32)"

# Grafana admin (required by infra/shared/k8s-bootstrap/helmfile.yaml)
export GRAFANA_ADMIN_PASSWORD="$(openssl rand -base64 32)"
# If Grafana OAuth is enabled:
export GRAFANA_OAUTH_CLIENT_SECRET="$(openssl rand -base64 32)"
```

The Helm values files in this repo point at those Secret names (`existingSecret`). They do not contain password values.

## Environment variables and Terraform

| Variable | Used for |
|----------|----------|
| `AIRFLOW_BASE_URL`, `AIRFLOW_USERNAME`, `AIRFLOW_PASSWORD` | Operator talking to Airflow (already read from the environment in the reconciler) |
| `GRAFANA_ADMIN_PASSWORD`, `GRAFANA_OAUTH_CLIENT_SECRET` | `helmfile` bootstrap (`requiredEnv`, no defaults) |
| `TF_VAR_subscription_id` | Azure subscription; copy `infra/azure/aks/terraform.tfvars.example` to a gitignored `terraform.tfvars` |
| `AZURE_TENANT_ID`, `AKS_OIDC_ISSUER` | Workload identity setup script |
| `GCP_PROJECT_ID` | GCP project id for any optional GCP example manifests |
| GitHub Actions secrets `GCP_PROJECT_ID`, `GCP_PROJECT_NUMBER`, `GKE_CLUSTER`, `DEPLOY_SA` | Site deploy workflows, if you enable them |

Let's Encrypt email in `k8s/ingress/cluster-issuer.yaml` is set to `ops@warblecloud.com`. Change it to a mailbox you control before issuing certificates.

## What was removed

Generate your own credentials as described above and never reuse example values from older documentation or forks.
