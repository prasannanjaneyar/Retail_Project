# Lidl Retail Application - Infrastructure as Code

This repository contains Terraform configurations and Azure DevOps pipeline for deploying a retail application infrastructure on Azure.

## Architecture Overview

- **Backend API**: .NET Core API running on Azure App Service
- **Frontend**: React SPA running on Azure App Service
- **Database**: Azure Cosmos DB with MongoDB API
- **Real-time**: Azure SignalR Service for live updates
- **Container Registry**: Azure Container Registry (ACR)
- **State Management**: Azure Storage Account (Terraform remote state)

## Repository Structure

```
├── azure-pipelines.yml           # Main CI/CD pipeline
├── main.tf                       # Root Terraform configuration
├── variables.tf                  # Input variables
├── outputs.tf                    # Output values
├── backend.tf                    # Remote state configuration
├── environments/
│   ├── dev.tfvars               # Development environment
│   ├── staging.tfvars           # Staging environment
│   └── prod.tfvars              # Production environment
├── modules/
│   ├── resource-group/          # Resource Group module
│   ├── acr/                     # Container Registry module
│   ├── app-service/             # App Service module
│   ├── signalr/                 # SignalR Service module
│   └── cosmos-mongo/            # Cosmos DB (MongoDB) module
└── apps/
    ├── backend/                 # Backend API application
    │   ├── Dockerfile
    │   └── src/
    └── frontend/                # Frontend SPA application
        ├── Dockerfile
        └── src/
```

## Prerequisites

- Azure subscription
- Azure DevOps organization
- Service Principal with Contributor access
- Azure Storage Account for Terraform state (see setup below)

## Initial Setup

### 1. Create Storage Account for Terraform State

```bash
# Variables
RESOURCE_GROUP_NAME="tfstate-rg"
STORAGE_ACCOUNT_NAME="lidltfstate${RANDOM}"
CONTAINER_NAME="tfstate"
LOCATION="westeurope"

# Create resource group
az group create --name $RESOURCE_GROUP_NAME --location $LOCATION

# Create storage account
az storage account create \
  --resource-group $RESOURCE_GROUP_NAME \
  --name $STORAGE_ACCOUNT_NAME \
  --sku Standard_LRS \
  --encryption-services blob

# Create blob container
az storage container create \
  --name $CONTAINER_NAME \
  --account-name $STORAGE_ACCOUNT_NAME
```

### 2. Configure Azure DevOps

1. Create a new Azure DevOps project
2. Create a Service Connection to Azure (ARM)
3. Create Variable Groups:
   - `terraform-state` with variables:
     - `BACKEND_RESOURCE_GROUP_NAME`
     - `BACKEND_STORAGE_ACCOUNT_NAME`
     - `BACKEND_CONTAINER_NAME`
   - `azure-credentials` with variables:
     - `ARM_CLIENT_ID`
     - `ARM_CLIENT_SECRET` (secret)
     - `ARM_SUBSCRIPTION_ID`
     - `ARM_TENANT_ID`

### 3. Push Code and Run Pipeline

```bash
git remote add origin <your-azure-devops-repo-url>
git push -u origin main
```

## Local Development

### Initialize Terraform

```bash
terraform init \
  -backend-config="resource_group_name=$BACKEND_RESOURCE_GROUP_NAME" \
  -backend-config="storage_account_name=$BACKEND_STORAGE_ACCOUNT_NAME" \
  -backend-config="container_name=$BACKEND_CONTAINER_NAME" \
  -backend-config="key=dev.tfstate"
```

### Plan Changes

```bash
terraform plan -var-file="environments/dev.tfvars"
```

### Apply Changes

```bash
terraform apply -var-file="environments/dev.tfvars"
```

## Pipeline Stages

1. **Build**: Build backend and frontend Docker images
2. **Push**: Push images to ACR
3. **Terraform Plan**: Generate execution plan
4. **Terraform Apply**: Deploy infrastructure (manual approval for prod)

## Environment Promotion

- **Dev**: Automatic deployment on main branch
- **Staging**: Automatic deployment on main branch
- **Prod**: Manual approval required

## Contributing

1. Create feature branch
2. Make changes
3. Test locally
4. Create pull request
5. Pipeline runs automatically

## Support

For issues or questions, contact the DevOps team.
