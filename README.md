# ☁️ Azure & Kubernetes Infrastructure with Terraform (`terraform-azure-kub-floci`)

![Terraform](https://img.shields.io/badge/Terraform-7B42BC?style=for-the-badge&logo=terraform&logoColor=white)
![Azure](https://img.shields.io/badge/Microsoft%20Azure-0078D4?style=for-the-badge&logo=microsoftazure&logoColor=white)
![Kubernetes](https://img.shields.io/badge/Kubernetes-326CE5?style=for-the-badge&logo=kubernetes&logoColor=white)
![GitHub Actions](https://img.shields.io/badge/GitHub%20Actions-2088FF?style=for-the-badge&logo=githubactions&logoColor=white)

## 🎯 Project Purpose
This repository serves as a hands-on engineering showcase demonstrating end-to-end **Infrastructure-as-Code (IaC)** workflows across **Microsoft Azure**, **Terraform**, and **Kubernetes**. Rather than relying on monolithic scripts, this project implements industry-standard modular design, multi-tier network segmentation, environment separation (`Dev`, `Staging`, `Production`), and automated architecture diagram generation to provision scalable, repeatable cloud infrastructure.

---

## 🗺️ Automated Architecture Overview

![Dev Environment Architecture](docs/architecture-Dev.jpg)

Using `.github/workflows/architecture.yaml`, the repository automatically parses the Terraform configuration for a selected environment (`Dev`, `Staging`, or `Production`) and abstracts low-level helper resources into a clean topology diagram:

- **Networking & Subnets (`azure-virtual-network`):**
  - **Public Subnet (`public`):** Hosts the jumpbox public IP (`jumpbox`) and network interface, protected by `public` NSG rules.
  - **Application Subnet (`app`):** Hosts private application compute (`private_my_app_ni`).
  - **AKS Subnet (`aks-subnet`):** Dedicated subnet for the Kubernetes cluster, secured via `aks-security-group` NSG.
  - **Database Subnet (`db`):** Isolated backend subnet for PostgreSQL server connectivity.
- **Compute & Applications:**
  - **Jumpbox (`public_jumpbox_VM`):** Public-facing Linux bastion VM for administrative access into private subnets.
  - **Private Application VM (`private_app_vm`):** Linux application host isolated from direct public internet ingress.
  - **Kubernetes Cluster (`azure-kube-cluster-main`):** Managed AKS cluster deployed into `aks-subnet`.
- **Data & Storage:**
  - **PostgreSQL (`PostgreSQL Server` / `PostgreSQL DB (app)`):** Backend relational database deployed into the isolated `db` subnet.

---

## 🏗️ Architectural & Engineering Highlights
- **DRY Modular Design (`modules/`):** Abstracted core cloud resources into reusable, composable Terraform modules to minimize code duplication and simplify maintenance.
- **Multi-Environment Isolation (`Environment/`):** Structured independent root configurations (`Dev`, `Staging`, and `Production`) with isolated provider setups, outputs, and `terraform.tfvars` variable sets.
- **Segmented Multi-Tier Networking:** Enforces least-privilege network boundaries by isolating AKS nodes, application compute, and PostgreSQL databases in dedicated subnets behind NSGs, exposing only a hardened bastion jumpbox publicly.
- **Automated Architecture Diagrams (`.github/workflows/architecture.yaml`):** On-demand GitHub Actions workflow allowing environment selection (`Dev`, `Staging`, `Production`) to generate up-to-date infrastructure diagrams directly from `.tf` definitions.
- **Containerized Tooling (`Dockerfile` & `docker-compose.yml`):** Supports reproducible local execution and workload testing.

---

## 📂 Repository Structure
```text
terraform-azure-kub-floci/
├── .github/
│   └── workflows/
│       └── architecture.yaml  # Automated architecture diagram generator per environment
├── Environment/
│   ├── Dev/                   # Dev environment root config & terraform.tfvars
│   ├── Staging/               # Staging environment root config & terraform.tfvars
│   └── Production/            # Production environment root config & terraform.tfvars
├── modules/                   # Reusable Terraform infrastructure & K8s modules
├── Dockerfile                 # Container image definition
├── docker-compose.yml         # Multi-container local setup
├── main.tf                    # Root resource orchestration
├── variables.tf               # Root input variable definitions
├── outputs.tf                 # Exported resource attributes & cluster endpoints
└── provider.tf                # Azure & Kubernetes provider configurations
