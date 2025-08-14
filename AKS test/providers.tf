# This file allows Terraform to use the SovCloud API for managing resources.
# It configures the AzureRM and AzAPI providers to connect to the SovCloud environment.
provider "azurerm" {
  features {}
  metadata_host                   = "management.sovcloud-api.fr"
  resource_provider_registrations = "none"
  subscription_id                 = var.subscription_id
}

# provider "azapi" {
#   use_cli = true
#   endpoint = [{
#     active_directory_authority_host = "https://login.sovcloud-identity.fr/"
#     resource_manager_audience       = "https://management.core.sovcloud-api.fr"
#     resource_manager_endpoint       = "https://management.sovcloud-api.fr"
#   }]
# }