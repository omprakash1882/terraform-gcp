# GKE Platform – Terraform

Private **GKE Standard** clusters for `dev`, `staging` and `prod`, with everything (VPC, subnets,
Cloud NAT, firewall, IAM, clusters, node pools, CI identity, state bucket) managed by Terraform
and deployed through GitHub Actions.

## Repository layout

```
.
├── bootstrap/                  # One-time setup: APIs, state bucket, CI service accounts, GitHub WIF
├── modules/                    # Reusable building blocks (no provider/backend config)
│   ├── vpc/                    #   VPC network + firewall rules
│   ├── subnets/                #   Subnets with secondary ranges (pods/services) + flow logs
│   ├── cloud-nat/              #   Cloud Router + Cloud NAT (auto or static egress IPs)
│   └── gke/                    #   Private GKE Standard cluster + node pools + node SA
├── envs/                       # One root module (own state) per environment
│   ├── dev/                    #   main.tf is identical in every env;
│   ├── staging/                #   only backend.tf and terraform.tfvars differ
│   └── prod/
├── .github/
│   ├── workflows/
│   │   ├── terraform-ci.yml     # PR: fmt, validate, tflint, checkov, plan per env -> PR comment
│   │   ├── terraform-cd.yml     # main: dev -> staging -> prod promotion
│   │   └── terraform-deploy.yml # reusable: plan, approval gate, apply saved plan
│   ├── dependabot.yml
│   └── CODEOWNERS
├── .tflint.hcl
├── .pre-commit-config.yaml
└── Makefile
```

**Rule of thumb:** change behaviour in `modules/`, change sizing/config in `envs/<env>/terraform.tfvars`.

## What each environment gets

```
VPC <env>-vpc
 └── subnet <env>-gke-us-central1  (nodes)  + secondary ranges: pods, services
      ├── Cloud Router + Cloud NAT <env>-nat   (egress for private nodes)
      ├── Firewall: IAP SSH (35.235.240.0/20) -> nodes tagged <env>-gke-node
      └── GKE <env>-gke  (private nodes, no public control-plane IP)
           ├── DNS endpoint (IAM-authenticated kubectl access)
           ├── Workload Identity, Dataplane V2, Shielded Nodes, Managed Prometheus
           └── node pool "default" (autoscaling, dedicated least-privilege node SA)
```

| | dev | staging | prod |
|---|---|---|---|
| Cluster type | zonal (`us-central1-a`) | regional | regional (HA) |
| Release channel | REGULAR | REGULAR | STABLE |
| Nodes | e2-standard-2, **spot**, 1–3 | e2-standard-2, 1–2 / zone | e2-standard-4, 1–5 / zone |
| NAT IPs | auto | auto | 2 static |
| Flow logs | off | on | on |
| Deletion protection | off | off | **on** |

### CIDR plan

Ranges are unique across environments so the VPCs can be peered or connected later.

| Env | Nodes | Pods | Services | Control plane |
|---|---|---|---|---|
| dev | 10.10.0.0/22 | 10.11.0.0/17 | 10.12.0.0/22 | 172.16.0.0/28 |
| staging | 10.20.0.0/22 | 10.21.0.0/17 | 10.22.0.0/22 | 172.16.0.16/28 |
| prod | 10.30.0.0/20 | 10.31.0.0/16 | 10.32.0.0/20 | 172.16.0.32/28 |

## First-time setup

### 1. Bootstrap (run once, locally)

```bash
gcloud auth application-default login
cd bootstrap
# edit terraform.tfvars -> set github_repository = "<owner>/<repo>"
terraform init
terraform apply
```

Then move the bootstrap state into the bucket it just created:

```bash
# uncomment the backend "gcs" block in bootstrap/versions.tf
terraform init -migrate-state
```

### 2. Configure GitHub

Push this repo to GitHub, then in **Settings → Secrets and variables → Actions → Variables** add:

| Variable | Value (from `terraform -chdir=bootstrap output`) |
|---|---|
| `GCP_WIF_PROVIDER` | `wif_provider` |
| `GCP_PLAN_SA` | `plan_service_account` |
| `GCP_APPLY_SA` | `apply_service_account` |

In **Settings → Environments** create `dev`, `staging`, `prod`. Add **required reviewers** to
`staging` and `prod`, and restrict their deployment branches to `main`.

In **Settings → Branches** protect `main`: require a PR, require status checks from `terraform-ci`,
require CODEOWNERS review. Update `.github/CODEOWNERS` with real teams/users.

### 3. Deploy

Open a PR → CI posts a plan per env → merge → CD applies `dev`, waits for approval, applies
`staging`, waits for approval, applies `prod`. Reviewers see the exact plan in the job summary
before approving, and the approved plan file is what gets applied.

## CI/CD security model

- **No service account keys.** GitHub Actions authenticates with Workload Identity Federation (OIDC).
- The WIF provider only accepts tokens from the configured repository.
- `tf-plan` (read-only `roles/viewer`, state read-only) is used for PR plans. Plans run with
  `-lock=false` so they never block a real apply.
- `tf-apply` can only be impersonated by workflows on `refs/heads/main`. Its project IAM admin role
  is conditioned so it can only grant the GKE node roles.

## Working locally

```bash
make plan ENV=dev        # init + plan
make apply ENV=dev       # apply the saved plan
make check               # fmt + validate + tflint
make lock                # refresh provider lock files for Mac + Linux
```

Local applies to `staging`/`prod` should be avoided. Let the pipeline do it.

## Accessing a cluster

```bash
terraform -chdir=envs/dev output -raw get_credentials_command | sh
kubectl get nodes
```

Access goes through the control plane's DNS endpoint and is authorised by IAM
(`roles/container.developer` or similar). No bastion or VPN needed.

## Cost notes

All three environments share one project. Running all three continuously costs roughly: GKE management
fee for 2 regional clusters (one zonal cluster per billing account is free), plus ~7 nodes minimum,
plus NAT and static IPs. Scale `dev` to zero or `terraform destroy` it when unused
(`gke_deletion_protection = false` allows this).

## Next steps for a real organisation

- Separate GCP project per environment (stronger isolation and IAM boundaries).
- Version modules with git tags (`source = "git::...//modules/gke?ref=v1.2.0"`) so envs can pin versions.
- Customer-managed encryption keys (CMEK) for etcd secrets (`database_encryption`).
- Scheduled drift-detection workflow (`terraform plan -detailed-exitcode` nightly).
- Binary Authorization and GKE Security Posture.
- Pin GitHub Actions to commit SHAs.
