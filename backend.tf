terraform {
  backend "azurerm" {
    # Backend configuration is provided via:
    # - Command line: terraform init -backend-config="key=dev.tfstate"
    # - Azure DevOps pipeline variables
    # 
    # Required variables:
    # - resource_group_name: Resource group containing the storage account
    # - storage_account_name: Storage account name for state files
    # - container_name: Blob container name (typically "tfstate")
    # - key: State file name (e.g., "dev.tfstate", "prod.tfstate")
    
    # Example manual initialization:
    # terraform init \
    #   -backend-config="resource_group_name=tfstate-rg" \
    #   -backend-config="storage_account_name=lidltfstate123456" \
    #   -backend-config="container_name=tfstate" \
    #   -backend-config="key=dev.tfstate"
  }
}
