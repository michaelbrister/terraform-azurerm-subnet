resource "azurerm_subnet" "this" {
  name                              = local.name
  resource_group_name               = var.resource_group_name
  virtual_network_name              = var.virtual_network_name
  address_prefixes                  = var.address_prefixes
  private_endpoint_network_policies = var.private_endpoint_nsg_enabled ? "NetworkSecurityGroupEnabled" : "Disabled"
  dynamic "delegation" {
    for_each = var.delegate_container_apps || var.delegate_app_service || var.delegate_dns_resolver ? [true] : []
    content {
      name = var.delegate_dns_resolver ? "dns-resolver-delegation" : var.delegate_app_service ? "app-service-delegation" : "container-apps-delegation"
      service_delegation {
        name    = var.delegate_dns_resolver ? "Microsoft.Network/dnsResolvers" : var.delegate_app_service ? "Microsoft.Web/serverFarms" : "Microsoft.App/environments"
        actions = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
      }
    }
  }
}
