provider "azurerm" {
  features {}
}

module "subnet" {
  source                  = "../.."
  workload                = "orders"
  environment             = "dev"
  location_short          = "eus"
  instance                = "01"
  resource_group_name     = "rg-orders-dev-eus-01"
  virtual_network_name    = "vnet-orders-dev-eus-01"
  address_prefixes        = ["10.10.0.0/24"]
  delegate_container_apps = true
}
