# URL Shortener

## What is this

A minimal URL shortener demo application built for a [STACKIT](https://stackit.de) YouTube tutorial. It demonstrates how to containerise a Node.js + PostgreSQL + Redis application and deploy it to STACKIT Cloud infrastructure (Container Registry, SKE, managed PostgreSQL, managed Redis).

## Run locally

```bash
docker compose up
```

Then open [http://localhost:8080](http://localhost:8080).

## Architecture

```
Browser (HTMX) ──► Node.js Backend ──► PostgreSQL (managed, persistent storage)
                                   └─► Redis (managed, cache + click counter)
```

Both services are packaged as separate Docker images and run as individual containers (or Kubernetes Deployments in production).

## Deployment to STACKIT (Terraform)

All infrastructure is provisioned and workloads are deployed via Terraform in a single `apply`.

### Prerequisites

1. **Service Account** — Create a STACKIT Service Account in the [portal](https://portal.stackit.cloud) with `project.owner` role. Download the key JSON.

2. **Container Registry** — Create a STACKIT Container Registry (SCR) in the portal (one-time manual step — no Terraform resource exists for this). Then log in:
   ```bash
   docker login registry.onstackit.de
   # Username: <your-service-account-email>
   # Password: <your-service-account-token>
   ```

3. **Set auth env var:**
   ```bash
   export STACKIT_SERVICE_ACCOUNT_KEY_PATH=/path/to/sa-key.json
   ```

### Deploy

```bash
cd terraform

# Copy and review variables
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars if needed

terraform init
terraform plan
terraform apply
```

Terraform will:
- Build and push the Docker images to STACKIT Container Registry
- Provision the SKE Kubernetes cluster
- Provision PostgreSQL Flex and Redis instances
- Deploy the backend and frontend workloads to Kubernetes

### Get the frontend URL

After `apply`, retrieve the LoadBalancer IP:

```bash
kubectl get svc frontend -n url-shortener -o jsonpath='{.status.loadBalancer.ingress[0].ip}'
```

Update `PUBLIC_BASE_URL` in `terraform/kubernetes.tf` to `http://<LB_IP>`, then re-run `terraform apply`.

### Tear down

```bash
terraform destroy
```
