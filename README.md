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

### Infrastructure Pipeline (`azure-Infra_pipelines.yml`)

Manual trigger (`trigger: none`) with an environment parameter (`myapp-dev`, `myapp-qa`, `myapp-prod`):

1. **Terraform Init & Plan** — Runs `init`, `validate`, and `plan` for the selected environment.
2. **Security Checks** — Runs `tflint`, `tfsec`, and `gitleaks` scans and surfaces findings as pipeline warnings.
3. **Manual Approval & Apply** — Waits for manual validation before executing `terraform apply -auto-approve`.

### Deployment Pipeline (`azure-Deployment_pipelines.yml`)

Manual trigger (`trigger: none`):

1. **Build Stage** — Installs Node.js `22.x`, runs `npm install` and `npm run build` inside `nextops-dashboard/`, and publishes the `dist/` output as the `drop` artifact.
2. **Deploy Stage** — Downloads the artifact, installs Nginx on the target VM (`vm-myapp-dev1`) over SSH, deploys files to `/var/www/html`, validates the Nginx config, and verifies `http://localhost/`.

## Contributing

1. Create a feature branch from `main`.
2. Make your changes and verify locally (`npm run build` / `terraform validate`).
3. Open a pull request with a clear summary of your changes.
