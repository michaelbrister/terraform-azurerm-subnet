# Azure Subnet

Use name_override for AzureBastionSubnet, AzureFirewallSubnet, AzureFirewallManagementSubnet or GatewaySubnet. This module reserves /27 or larger for gateways and /26 or larger for firewall and Bastion. Use delegate_dns_resolver for separate inbound and outbound /24 to /28 subnets.

## Usage

Place the calling root beside this module, configure AzureRM there and replace the sample values.

```hcl
module "subnet" {
  source               = "../terraform-azurerm-subnet"
  workload             = "orders"
  environment          = "dev"
  resource_group_name  = "rg-orders-dev-eus-01"
  virtual_network_name = "vnet-orders-dev-eus-01"
  address_prefixes     = ["10.10.0.0/24"]
}
```

See the [basic example](examples/basic) and [complete example](examples/complete) for full configurations.

## Terratest

Run `make test` for offline input checks. Run `make test-integration` for the Go suite, including mocked Terraform plans and validation of both examples. The tests use temporary directories and do not provision Azure resources.

## Module checks

Run `make docs` after changing the interface. Run `make check` for formatting, validation, TFLint, mocked tests, documentation drift and a Trivy configuration scan. Run `make test-integration` for the provider-backed mock suite. See the CI workflow for tool versions and sibling repositories required alongside this checkout.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.9.0 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | ~> 4.81 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_azurerm"></a> [azurerm](#provider\_azurerm) | ~> 4.81 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [azurerm_subnet.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/subnet) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_address_prefixes"></a> [address\_prefixes](#input\_address\_prefixes) | Address prefixes for the subnet. | `list(string)` | n/a | yes |
| <a name="input_delegate_app_service"></a> [delegate\_app\_service](#input\_delegate\_app\_service) | Delegate the integration subnet to App Service. | `bool` | `false` | no |
| <a name="input_delegate_container_apps"></a> [delegate\_container\_apps](#input\_delegate\_container\_apps) | Delegate container apps for the subnet. | `bool` | `false` | no |
| <a name="input_delegate_dns_resolver"></a> [delegate\_dns\_resolver](#input\_delegate\_dns\_resolver) | Delegate a dedicated IPv4 /24 through /28 subnet to Microsoft.Network/dnsResolvers. | `bool` | `false` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment identifier used in CAF naming and default tags (e.g., dev, test, stg, prod). | `string` | n/a | yes |
| <a name="input_instance"></a> [instance](#input\_instance) | Optional instance suffix for CAF naming when deploying multiple instances (e.g., 001, 01). | `string` | `null` | no |
| <a name="input_location_short"></a> [location\_short](#input\_location\_short) | Optional short Azure region code for CAF naming (e.g., eus, eus2, wus2, weu, neu, uks, cac). Omit to keep names shorter. | `string` | `null` | no |
| <a name="input_name_override"></a> [name\_override](#input\_name\_override) | Optional snet- name or exact reserved Bastion, firewall or gateway subnet name. | `string` | `null` | no |
| <a name="input_private_endpoint_nsg_enabled"></a> [private\_endpoint\_nsg\_enabled](#input\_private\_endpoint\_nsg\_enabled) | Apply network security group policies to private endpoints without enabling route table policies. | `bool` | `false` | no |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | Resource group name for the subnet. | `string` | n/a | yes |
| <a name="input_virtual_network_name"></a> [virtual\_network\_name](#input\_virtual\_network\_name) | Virtual network name for the subnet. | `string` | n/a | yes |
| <a name="input_workload"></a> [workload](#input\_workload) | Short workload or application name used in CAF naming (snet-<workload>-<environment>[-<location\_short>][-<instance>]). | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_id"></a> [id](#output\_id) | Id of the subnet. |
| <a name="output_name"></a> [name](#output\_name) | Name of the subnet. |
<!-- END_TF_DOCS -->