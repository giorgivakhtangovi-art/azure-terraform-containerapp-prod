# Enterprise Microservice & Terraform IaC Pipeline on Azure

An end-to-end DevOps pipeline that provisions cloud infrastructure using **Terraform** and automates containerized deployments to **Azure Container Apps** via **GitHub Actions**.

## Architecture & CI/CD Flow
```text
[GitHub Push (main)] ──▶ [GitHub Actions CI/CD]
                           │
        ┌──────────────────┴──────────────────┐
        ▼                                     ▼
[1. Docker Build & Push]              [2. Terraform Apply (IaC)]
        │                                     │
        ▼                                     ▼
[Azure Container Registry] ◄──pulls── [Azure Container App (1–3 Replicas)]
                                              │
                                              ├──▶ [HTTPS Ingress (:8000) + /health Probe]
                                              └──▶ [Azure Log Analytics Workspace]
```

## Key Engineering Highlights
* **100% Infrastructure as Code (Terraform):** Automatically provisions the Azure Resource Group, Log Analytics Workspace, Container Apps Environment, and auto-scaling Container App (`1–3` replicas) with zero manual portal clicks.
* **Immutable SHA-Tagged Releases:** Every commit builds a slim Linux container (`python:3.11-slim` + `Gunicorn`) tagged with the exact Git commit SHA (`${{ github.sha }}`) for reliable rollbacks.
* **Production Health & Observability:** Configured HTTP `/health` liveness probes and centralized Azure Log Analytics monitoring.
* **Zero-Trust Secret Management:** Authenticated Terraform via Azure Service Principal RBAC (`AZURE_CREDENTIALS`) and isolated registry credentials inside GitHub Encrypted Secrets.
