# 🚀 NextOps: Zero-to-Cloud Industrial Dashboard & DevSecOps Pipeline

End-to-end Infrastructure as Code (IaC), CI/CD pipelines, and frontend application for deploying the **NextOps Dashboard** on **Microsoft Azure**.

## Overview

This repository brings together:

- **Terraform Modules** (`module/`) — Reusable Azure infrastructure building blocks.
- **Environment Configurations** (`environment/`) — Separate configurations for `myapp-dev`, `myapp-qa`, and `myapp-prod` using a remote Azure Storage backend.
- **Azure DevOps Pipelines** — Automated infrastructure provisioning (with security scanning and manual approval) and application deployment to Linux VMs running Nginx.
- **NextOps Dashboard** (`nextops-dashboard/`) — A React + TypeScript + Vite web dashboard with 3D visualization, charts, maps, and a container-ready Nginx setup.

## Repository Structure

```text
NextOps-Dashboard-cicd/
├── azure-Infra_pipelines.yml        # Terraform CI/CD pipeline (plan, security scan, approval, apply)
├── azure-Deployment_pipelines.yml   # React app build & SSH/Nginx deployment pipeline
├── environment/
│   ├── myapp-dev/                   # Dev environment Terraform config & tfvars
│   ├── myapp-qa/                    # QA environment Terraform config & tfvars
│   └── myapp-prod/                  # Prod environment Terraform config & tfvars
├── module/
│   ├── data_nic_subnet/
│   ├── linux_vm/
│   ├── network_interface/
│   ├── public_ip/
│   ├── resource_association/
│   ├── resource_group/
│   ├── security_group/
│   ├── storage-container/
│   ├── subnet/
│   └── virtual_network/
└── nextops-dashboard/               # React + TypeScript + Vite frontend app
    ├── Dockerfile                   # Multi-stage Node 20 build + Nginx Alpine image
    ├── nginx.conf                   # Custom Nginx config for SPA routing
    ├── package.json
    └── src/
```

## Tech Stack

- **Cloud & IaC**: Microsoft Azure, Terraform (`hashicorp/azurerm` `5.16.0`)
- **CI/CD**: Azure DevOps Pipelines (self-hosted agent)
- **Security Scanning**: TFLint, tfsec, Gitleaks
- **Frontend**: React 19, TypeScript, Vite 8, Tailwind CSS v4
- **Visualization**: Three.js / React Three Fiber, Recharts, Leaflet, Lucide React
- **Web Server / Runtime**: Nginx (Linux VM or Docker)

## Getting Started

### 1. Run the Frontend Locally

Prerequisites: **Node.js** (v20+ / v22.x used in CI) and **npm**.

```bash
cd nextops-dashboard
npm install
npm run dev
```

Build for production:

```bash
npm run build
npm run preview
```

Lint the codebase:

```bash
npm run lint
```

### 2. Run with Docker

```bash
cd nextops-dashboard
docker build -t nextops-dashboard .
docker run -p 8080:80 nextops-dashboard
```

The app will be available at `http://localhost:8080`.

### 3. Provision Infrastructure with Terraform

Prerequisites: **Terraform** and authenticated **Azure CLI** (`az login`).

```bash
cd environment/myapp-dev
terraform init
terraform validate
terraform plan
```

> Note: Remote state is configured in `provider.tf` using the Azure Storage account `sttfstateawanish01` and container `tfstate`.

## CI/CD Pipelines

### YAML Pipeline Concepts Used

Both pipelines are written in Azure DevOps YAML using the following key configuration blocks:

| YAML Key | Value / Example | Purpose |
|----------|-----------------|---------|
| `trigger` | `none` | Disables automatic CI triggers so pipelines are run manually when needed. |
| `pool` | `New Self Hosted Agent` | Runs build, Terraform, and deployment jobs on the custom self-hosted agent pool (`pool: server` is used for the agentless manual approval step). |
| `parameters` | `name: environment`, `type: string`, `default: myapp-dev`, `values: [myapp-dev, myapp-qa, myapp-prod]` | Lets the user pick the target environment at run time; referenced using `${{ parameters.environment }}` in working directories and state keys. |
| `stages` / `jobs` | `terraforminitandplan`, `securitychecks`, `apply`, `Build`, `publishartifacts` | Splits the pipeline into logical phases and units of execution. |
| `dependsOn` | `dependsOn: [terraforminitandplan, securitychecks]` | Controls execution order so `apply` runs only after plan and security checks finish, and `publishartifacts` runs only after `Build`. |
| `deployment` / `strategy` | `DeploytoDevStage` (`environment: myapp-dev`, `runOnce.deploy`) | Tracks deployment history against the Azure DevOps `myapp-dev` environment and executes the deploy steps once per run. |
| `timeoutInMinutes` | `1440` (24 hours) | Sets how long the `approval` job waits for manual sign-off before timing out. |
| Built-in Variables | `$(System.DefaultWorkingDirectory)`, `$(Agent.TempDirectory)`, `$(Pipeline.Workspace)` | Point to the checked-out repo path, temporary folder (for `gitleaks.json`), and downloaded artifact directory. |
| Service Connections | `Awaniahcom` (Azure RM), `vm-myapp-dev1` (SSH) | Store credentials securely in Azure DevOps for Terraform backend/apply and SSH deployment tasks. |

### Infrastructure Pipeline (`azure-Infra_pipelines.yml`)

Manual trigger (`trigger: none`) with an environment parameter (`myapp-dev`, `myapp-qa`, `myapp-prod`). Runs on the `New Self Hosted Agent` pool.

#### Stage 1: Terraform Init & Plan (`terraforminitandplan`)

| Step | Command / Task | What Happens |
|------|----------------|--------------|
| Checkout | `checkout: self` (`clean: true`) | Pulls a clean copy of the repository onto the agent. |
| Init | `terraform init` (`TerraformTask@5`) | Downloads the `azurerm` provider and modules, and connects to the remote Azure Storage backend (`sttfstateawanish01` / `tfstate` / `<env>.tfstate`). |
| Validate | `terraform validate` (`TerraformTask@5`) | Checks Terraform syntax, variable references, and module configuration locally without changing cloud resources. |
| Plan | `terraform plan` (`TerraformTask@5`) | Compares local code with remote state and prints the exact resources that will be created, modified, or destroyed. |

#### Stage 2: Security Checks (`securitychecks`)

| Step | Command | What Happens |
|------|---------|--------------|
| TFLint Scan | `tflint.exe --init --config=".tflint.hcl"` & `tflint.exe --recursive --config=".tflint.hcl" --format=compact --force` | Lints all Terraform files for best practices, deprecations, and provider-specific issues; logs findings as Azure DevOps warnings. |
| tfsec Scan | `tfsec.exe environment\myapp-dev --tfvars-file environment\myapp-dev\terraform.tfvars --soft-fail --no-colour` | Scans Terraform code and `terraform.tfvars` for security misconfigurations (e.g., open NSG rules, weak defaults) without failing the pipeline (`--soft-fail`). |
| Gitleaks Scan | `gitleaks.exe git . --redact --exit-code 0 --report-format json --report-path gitleaks.json` | Scans Git history for accidentally committed secrets/credentials, writes a redacted JSON report, and logs any findings as pipeline warnings. |

#### Stage 3: Manual Approval & Apply (`apply`)

| Step | Command / Task | What Happens |
|------|----------------|--------------|
| Manual Approval | `ManualValidation@1` | Pauses the pipeline (up to 24 hours) so an approver can review the Terraform plan and security scan warnings before proceeding. |
| Init | `terraform init` (`TerraformTask@5`) | Re-initializes the selected environment and reconnects to the remote backend for the apply job. |
| Apply | `terraform apply -auto-approve` (`TerraformTask@5`) | Provisions or updates the Azure infrastructure automatically without an interactive confirmation prompt. |

---

### Deployment Pipeline (`azure-Deployment_pipelines.yml`)

Manual trigger (`trigger: none`). Runs on the `New Self Hosted Agent` pool.

#### Stage 1: Build Stage (`Build`)

| Step | Command / Task | What Happens |
|------|----------------|--------------|
| Install Node.js | `UseNode@1` (`version: 22.x`) | Ensures Node.js `22.x` and npm are available on the build agent. |
| Install Dependencies | `npm install` (in `nextops-dashboard/`) | Reads `package.json` / `package-lock.json` and installs all frontend packages into `nextops-dashboard/node_modules/`. |
| Build App | `npm run build` (runs `tsc -b && vite build`) | Type-checks TypeScript code and bundles React/CSS/assets into optimized static files inside the **`nextops-dashboard/dist/`** folder. |
| Publish Artifacts | `PublishBuildArtifacts@1` (`ArtifactName: drop`) | Uploads the `nextops-dashboard/dist/` folder to Azure Pipelines as a build artifact named **`drop`** so the deploy stage can reuse it. |

#### Stage 2: Deploy Stage (`publishartifacts`)

| Step | Command / Task | What Happens |
|------|----------------|--------------|
| Download Artifacts | `DownloadPipelineArtifact@2` (`artifactName: drop`) | Downloads the `drop` artifact (built `dist/` files) into `$(Pipeline.Workspace)/drop`. |
| Install Nginx | `sudo apt-get update && sudo apt-get install -y nginx && sudo chown -R vm-myapp-dev1:vm-myapp-dev1 /var/www/html` (via SSH) | Updates packages on the target VM (`vm-myapp-dev1`), installs Nginx, and sets ownership of the web root `/var/www/html` so the SSH user can copy files there. |
| Copy Artifacts | `CopyFilesOverSSH@0` (`cleanTargetFolder: true`) | Clears old files from `/var/www/html` and copies the new built static files from `drop` to the VM. |
| Verify Deployment | `sudo nginx -t && sudo systemctl is-active --quiet nginx && curl -f http://localhost/` (via SSH) | Validates Nginx syntax, confirms the Nginx service is running, and performs a local HTTP check to verify the dashboard is being served. |

## Contributing

1. Create a feature branch from `main`.
2. Make your changes and verify locally (`npm run build` / `terraform validate`).
3. Open a pull request with a clear summary of your changes.
