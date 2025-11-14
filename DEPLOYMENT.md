# Deployment Guide

## Pre-requisites

### 1. Azure Resources Setup

#### Create Service Principal

```bash
# Create service principal
az ad sp create-for-rbac --name "lidl-retail-sp" --role="Contributor" --scopes="/subscriptions/YOUR_SUBSCRIPTION_ID"

# Output will be similar to:
{
  "appId": "xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx",
  "displayName": "lidl-retail-sp",
  "password": "xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx",
  "tenant": "xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"
}
```

Save these values:
- `appId` = ARM_CLIENT_ID
- `password` = ARM_CLIENT_SECRET
- `tenant` = ARM_TENANT_ID
- Your subscription ID = ARM_SUBSCRIPTION_ID

#### Create Terraform State Storage

```bash
# Set variables
RESOURCE_GROUP_NAME="tfstate-rg"
STORAGE_ACCOUNT_NAME="lidltfstate$(openssl rand -hex 3)"
CONTAINER_NAME="tfstate"
LOCATION="westeurope"

# Create resource group
az group create \
  --name $RESOURCE_GROUP_NAME \
  --location $LOCATION

# Create storage account
az storage account create \
  --resource-group $RESOURCE_GROUP_NAME \
  --name $STORAGE_ACCOUNT_NAME \
  --sku Standard_LRS \
  --encryption-services blob \
  --location $LOCATION

# Create blob container
az storage container create \
  --name $CONTAINER_NAME \
  --account-name $STORAGE_ACCOUNT_NAME

# Get storage account key
ACCOUNT_KEY=$(az storage account keys list \
  --resource-group $RESOURCE_GROUP_NAME \
  --account-name $STORAGE_ACCOUNT_NAME \
  --query '[0].value' -o tsv)

echo "Storage Account Name: $STORAGE_ACCOUNT_NAME"
echo "Container Name: $CONTAINER_NAME"
```

### 2. Azure DevOps Setup

#### Create Azure DevOps Project

1. Go to https://dev.azure.com
2. Create a new project: "Lidl-Retail-Infrastructure"
3. Navigate to Project Settings

#### Create Service Connection

1. Go to Project Settings > Service connections
2. Create new service connection
3. Select "Azure Resource Manager"
4. Choose "Service principal (manual)"
5. Enter the service principal details from step 1
6. Name it: `azure-arm-connection`
7. Check "Grant access permission to all pipelines"

#### Create Variable Groups

##### Variable Group: `terraform-state`

1. Go to Pipelines > Library
2. Create variable group: `terraform-state`
3. Add variables:
   - `BACKEND_RESOURCE_GROUP_NAME` = `tfstate-rg`
   - `BACKEND_STORAGE_ACCOUNT_NAME` = Your storage account name
   - `BACKEND_CONTAINER_NAME` = `tfstate`

##### Variable Group: `azure-credentials`

1. Create variable group: `azure-credentials`
2. Add variables:
   - `ARM_CLIENT_ID` = Service principal app ID
   - `ARM_CLIENT_SECRET` = Service principal password (mark as secret)
   - `ARM_SUBSCRIPTION_ID` = Your subscription ID
   - `ARM_TENANT_ID` = Your tenant ID

#### Create Azure Container Registry Service Connection

1. First deploy ACR using Terraform (see below)
2. Go to Project Settings > Service connections
3. Create new "Docker Registry" service connection
4. Select "Azure Container Registry"
5. Select your subscription and ACR
6. Name it: `acr-service-connection`

### 3. Initial Terraform Deployment (Manual)

Since ACR must exist before the pipeline can push images, deploy it manually first:

```bash
# Clone repository
git clone <your-repo-url>
cd lidl-retail-terraform

# Initialize Terraform
terraform init \
  -backend-config="resource_group_name=tfstate-rg" \
  -backend-config="storage_account_name=$STORAGE_ACCOUNT_NAME" \
  -backend-config="container_name=tfstate" \
  -backend-config="key=dev.tfstate"

# Deploy only ACR first
terraform apply \
  -var-file="environments/dev.tfvars" \
  -target=module.acr \
  -target=module.resource_group

# Note the ACR login server from outputs
terraform output acr_login_server
```

### 4. Configure Azure DevOps Pipeline

#### Create Pipeline

1. Go to Pipelines > Pipelines
2. Click "New pipeline"
3. Select "Azure Repos Git"
4. Select your repository
5. Choose "Existing Azure Pipelines YAML file"
6. Select `/azure-pipelines.yml`
7. Review and run

#### Create Environments

1. Go to Pipelines > Environments
2. Create environment: `dev`
3. Create environment: `prod`
   - Add approval check (optional)
   - Add required reviewers

## Deployment Workflow

### Automatic Deployment

1. **Commit to main branch**:
   ```bash
   git add .
   git commit -m "Update infrastructure"
   git push origin main
   ```

2. **Pipeline stages**:
   - Build backend and frontend Docker images
   - Push images to ACR
   - Run Terraform plan for dev
   - Deploy to dev (automatic)
   - Run Terraform plan for prod
   - Deploy to prod (requires approval)

### Manual Deployment

#### Deploy Development Environment

```bash
# Initialize
terraform init \
  -backend-config="resource_group_name=tfstate-rg" \
  -backend-config="storage_account_name=$STORAGE_ACCOUNT_NAME" \
  -backend-config="container_name=tfstate" \
  -backend-config="key=dev.tfstate"

# Plan
terraform plan -var-file="environments/dev.tfvars" -var="image_tag=latest"

# Apply
terraform apply -var-file="environments/dev.tfvars" -var="image_tag=latest"
```

#### Deploy Production Environment

```bash
# Initialize with prod state
terraform init \
  -backend-config="resource_group_name=tfstate-rg" \
  -backend-config="storage_account_name=$STORAGE_ACCOUNT_NAME" \
  -backend-config="container_name=tfstate" \
  -backend-config="key=prod.tfstate"

# Plan
terraform plan -var-file="environments/prod.tfvars" -var="image_tag=v1.0.0"

# Apply
terraform apply -var-file="environments/prod.tfvars" -var="image_tag=v1.0.0"
```

## Post-Deployment

### Verify Deployment

```bash
# Get outputs
terraform output

# Test backend API
curl https://$(terraform output -raw backend_app_service_url)/health

# Test frontend
curl https://$(terraform output -raw frontend_app_service_url)/health
```

### Access Application

```bash
# Get application URLs
echo "Backend API: $(terraform output -raw backend_app_service_url)"
echo "Frontend: $(terraform output -raw frontend_app_service_url)"
echo "Swagger: $(terraform output -raw backend_app_service_url)/swagger"
```

### Populate Test Data

```bash
# Create a sample product
BACKEND_URL=$(terraform output -raw backend_app_service_url)

curl -X POST "$BACKEND_URL/api/products" \
  -H "Content-Type: application/json" \
  -d '{
    "sku": "LIDL-001",
    "name": "Organic Bananas",
    "description": "Fresh organic bananas from sustainable farms",
    "category": "Fruits",
    "categoryId": "cat-fruits",
    "price": 2.99,
    "discountPrice": 2.49,
    "inStock": true
  }'
```

## Monitoring and Troubleshooting

### View Logs

```bash
# Backend App Service logs
az webapp log tail \
  --name $(terraform output -raw backend_app_service_name) \
  --resource-group $(terraform output -raw resource_group_name)

# Frontend App Service logs
az webapp log tail \
  --name $(terraform output -raw frontend_app_service_name) \
  --resource-group $(terraform output -raw resource_group_name)
```

### Common Issues

#### Issue: Pipeline fails at Docker push
**Solution**: Ensure ACR service connection is created and has correct permissions

#### Issue: App Service shows "Application Error"
**Solution**: 
1. Check application logs
2. Verify environment variables
3. Ensure Docker image exists in ACR

#### Issue: Terraform state lock
**Solution**:
```bash
terraform force-unlock <LOCK_ID>
```

#### Issue: Cosmos DB connection fails
**Solution**: 
1. Check connection string in app settings
2. Verify network access (firewall rules)
3. Ensure MongoDB driver compatibility

## Cleanup

### Destroy Infrastructure

```bash
# Development
terraform destroy -var-file="environments/dev.tfvars"

# Production
terraform destroy -var-file="environments/prod.tfvars"

# Remove state storage (optional)
az group delete --name tfstate-rg --yes
```

## Security Best Practices

1. **Rotate secrets regularly**: Update service principal credentials
2. **Enable Azure AD authentication**: For production deployments
3. **Use managed identities**: Where possible instead of connection strings
4. **Enable diagnostic logging**: For all Azure resources
5. **Implement network restrictions**: Use private endpoints in production
6. **Regular security audits**: Review access logs and configurations

## Cost Optimization

1. **Development**: Use Basic/Free tiers (B1, Free_F1)
2. **Production**: Use appropriate SKUs based on load
3. **Autoscaling**: Enable for App Services in production
4. **Reserved instances**: For predictable workloads
5. **Monitoring**: Set up budget alerts

## Support

For issues or questions:
- Check Azure DevOps pipeline logs
- Review Terraform plan output
- Consult Azure Portal for resource status
- Contact DevOps team
