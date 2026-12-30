mock_provider "azurerm" {}

variables {
  workload                = "Orders"
  environment             = "dev"
  location_short          = "eus"
  instance                = "01"
  resource_group_name     = "rg-orders-dev-eus-01"
  virtual_network_name    = "vnet-orders-dev-eus-01"
  address_prefixes        = ["10.10.0.0/24"]
  delegate_container_apps = true
}

run "resolved_name" {
  command = plan
  assert {
    condition     = output.name == "snet-orders-dev-eus-01"
    error_message = "Failed resolved name check."
  }
}

run "subnet_settings" {
  command = plan
  assert {
    condition     = one(azurerm_subnet.this.address_prefixes) == "10.10.0.0/24" && one(one(azurerm_subnet.this.delegation).service_delegation).name == "Microsoft.App/environments"
    error_message = "Failed subnet settings check."
  }
}

run "private_endpoint_subnet" {
  command = plan
  variables { delegate_container_apps = false }
  assert {
    condition     = length(azurerm_subnet.this.delegation) == 0 && azurerm_subnet.this.private_endpoint_network_policies == "Disabled"
    error_message = "Failed private endpoint subnet check."
  }
}

run "app_service" {
  command = plan
  variables {
    delegate_app_service    = true
    delegate_container_apps = false
  }
  assert {
    condition     = one(azurerm_subnet.this.delegation).service_delegation[0].name == "Microsoft.Web/serverFarms"
    error_message = "Expected App Service delegation."
  }
}

run "bastion_subnet" {
  command = plan
  variables {
    name_override           = "AzureBastionSubnet"
    delegate_container_apps = false
    address_prefixes        = ["10.10.0.0/26"]
  }
  assert {
    condition     = output.name == "AzureBastionSubnet" && length(azurerm_subnet.this.delegation) == 0
    error_message = "Preserve the reserved Bastion subnet name."
  }
}
run "undersized_bastion" {
  command = plan
  variables {
    name_override           = "AzureBastionSubnet"
    delegate_container_apps = false
    address_prefixes        = ["10.10.0.0/27"]
  }
  expect_failures = [var.name_override]
}
run "GatewaySubnet" {
  command = plan
  variables {
    delegate_container_apps = false
    name_override           = "GatewaySubnet"
    address_prefixes        = ["10.0.0.0/27"]
  }
  assert {
    condition     = output.name == "GatewaySubnet"
    error_message = "Check GatewaySubnet."
  }
}
run "AzureFirewallSubnet" {
  command = plan
  variables {
    delegate_container_apps = false
    name_override           = "AzureFirewallSubnet"
    address_prefixes        = ["10.0.0.0/26"]
  }
  assert {
    condition     = output.name == "AzureFirewallSubnet"
    error_message = "Check AzureFirewallSubnet."
  }
}
run "AzureFirewallManagementSubnet" {
  command = plan
  variables {
    delegate_container_apps = false
    name_override           = "AzureFirewallManagementSubnet"
    address_prefixes        = ["10.0.0.0/26"]
  }
  assert {
    condition     = output.name == "AzureFirewallManagementSubnet"
    error_message = "Check AzureFirewallManagementSubnet."
  }
}
run "resolver" {
  command = plan
  variables {
    delegate_container_apps = false
    delegate_dns_resolver   = true
    address_prefixes        = ["10.0.0.0/28"]
  }
  assert {
    condition     = one(azurerm_subnet.this.delegation).service_delegation[0].name == "Microsoft.Network/dnsResolvers"
    error_message = "Check resolver."
  }
}
run "invalid_resolver_size" {
  command = plan
  variables {
    delegate_container_apps = false
    delegate_dns_resolver   = true
    address_prefixes        = ["10.0.0.0/29"]
  }
  expect_failures = [var.delegate_dns_resolver]
}
run "endpoint_policy" {
  command = plan
  variables {
    private_endpoint_nsg_enabled = true
    delegate_container_apps      = false
  }
  assert {
    condition     = azurerm_subnet.this.private_endpoint_network_policies == "NetworkSecurityGroupEnabled"
    error_message = "Unexpected endpoint policy configuration."
  }
}
