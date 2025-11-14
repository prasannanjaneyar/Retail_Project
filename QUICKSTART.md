# Quick Start Guide

## For DevOps Engineers

### 1. Clone and Initialize

```bash
git clone <repository-url>
cd lidl-retail-terraform

# Set your environment variables
export ARM_CLIENT_ID="your-client-id"
export ARM_CLIENT_SECRET="your-client-secret"
export ARM_SUBSCRIPTION_ID="your-subscription-id"
export ARM_TENANT_ID="your-tenant-id"

# Initialize Terraform
terraform init \
  -backend-config="resource_group_name=tfstate-rg" \
  -backend-config="storage_account_name=lidltfstate123456" \
  -backend-config="container_name=tfstate" \
  -backend-config="key=dev.tfstate"
```

### 2. Deploy Infrastructure

```bash
# Review plan
terraform plan -var-file="environments/dev.tfvars"

# Deploy
terraform apply -var-file="environments/dev.tfvars" -auto-approve
```

### 3. Get URLs

```bash
terraform output
```

## For Developers

### Backend Development

```bash
cd apps/backend/src

# Run locally
dotnet run

# API will be available at http://localhost:8080
# Swagger UI at http://localhost:8080/swagger
```

### Frontend Development

```bash
cd apps/frontend

# Install dependencies
npm install

# Set environment variables
echo "REACT_APP_API_URL=http://localhost:8080" > .env.local
echo "REACT_APP_ENVIRONMENT=development" >> .env.local

# Run development server
npm start

# App will be available at http://localhost:3000
```

### Build Docker Images Locally

```bash
# Backend
cd apps/backend
docker build -t lidl-retail-backend:local .
docker run -p 8080:8080 lidl-retail-backend:local

# Frontend
cd apps/frontend
docker build -t lidl-retail-frontend:local .
docker run -p 3000:80 lidl-retail-frontend:local
```

## Common Commands

### Terraform

```bash
# Format code
terraform fmt -recursive

# Validate configuration
terraform validate

# Show current state
terraform show

# List resources
terraform state list

# Get specific output
terraform output backend_app_service_url
```

### Azure CLI

```bash
# Login
az login

# Set subscription
az account set --subscription "Your Subscription Name"

# List resources
az resource list --resource-group rg-lidlretail-dev

# View app service logs
az webapp log tail --name app-backend-lidlretail-dev-abc123 --resource-group rg-lidlretail-dev
```

### Docker

```bash
# Login to ACR
az acr login --name acr-lidlretail-dev-abc123

# List images
az acr repository list --name acr-lidlretail-dev-abc123

# Show tags
az acr repository show-tags --name acr-lidlretail-dev-abc123 --repository lidl-retail-backend
```

## Environment Variables Reference

### Backend (.NET)

| Variable | Description | Example |
|----------|-------------|---------|
| `ASPNETCORE_ENVIRONMENT` | Environment name | `Development`, `Production` |
| `ConnectionStrings__MongoDB` | MongoDB connection string | From Cosmos DB |
| `Azure__SignalR__ConnectionString` | SignalR connection string | From Azure SignalR |

### Frontend (React)

| Variable | Description | Example |
|----------|-------------|---------|
| `REACT_APP_API_URL` | Backend API URL | `https://app-backend-...azurewebsites.net` |
| `REACT_APP_SIGNALR_URL` | SignalR Service URL | `https://signalr-...service.signalr.net` |
| `REACT_APP_ENVIRONMENT` | Environment name | `development`, `production` |

## Testing Checklist

- [ ] Backend health endpoint returns 200: `/health`
- [ ] Frontend loads successfully
- [ ] Swagger UI accessible: `/swagger`
- [ ] Can create a product via API
- [ ] Frontend displays products
- [ ] SignalR real-time updates work
- [ ] Cosmos DB connection successful

## Troubleshooting

### Issue: "Failed to connect to MongoDB"
```bash
# Verify connection string
az cosmosdb keys list --name cosmos-lidlretail-dev-abc123 --resource-group rg-lidlretail-dev --type connection-strings

# Check firewall rules
az cosmosdb show --name cosmos-lidlretail-dev-abc123 --resource-group rg-lidlretail-dev
```

### Issue: "Container failed to start"
```bash
# Check app service logs
az webapp log tail --name app-backend-lidlretail-dev-abc123 --resource-group rg-lidlretail-dev

# Verify image exists
az acr repository show --name acr-lidlretail-dev-abc123 --repository lidl-retail-backend
```

### Issue: "CORS error in browser"
```bash
# Verify CORS settings in App Service
az webapp config appsettings list --name app-backend-lidlretail-dev-abc123 --resource-group rg-lidlretail-dev
```

## API Examples

### Create Product

```bash
curl -X POST "https://your-backend-url/api/products" \
  -H "Content-Type: application/json" \
  -d '{
    "sku": "LIDL-001",
    "name": "Organic Bananas",
    "description": "Fresh organic bananas",
    "category": "Fruits",
    "categoryId": "cat-fruits",
    "price": 2.99,
    "inStock": true
  }'
```

### Get Products

```bash
curl "https://your-backend-url/api/products?page=1&pageSize=10"
```

### Get Product by ID

```bash
curl "https://your-backend-url/api/products/{id}"
```

## Next Steps

1. ✅ Review the [README.md](README.md) for architecture overview
2. ✅ Check [DEPLOYMENT.md](DEPLOYMENT.md) for detailed deployment instructions
3. ✅ Explore the Terraform modules in `/modules`
4. ✅ Customize environment configurations in `/environments`
5. ✅ Set up CI/CD pipeline in Azure DevOps

## Resources

- [Terraform Azure Provider Docs](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)
- [Azure App Service Documentation](https://docs.microsoft.com/azure/app-service/)
- [Azure Cosmos DB for MongoDB](https://docs.microsoft.com/azure/cosmos-db/mongodb/)
- [Azure SignalR Service](https://docs.microsoft.com/azure/azure-signalr/)
- [Azure Container Registry](https://docs.microsoft.com/azure/container-registry/)
