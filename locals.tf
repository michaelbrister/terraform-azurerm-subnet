locals {
  caf_prefix     = "snet"
  generated_name = lower(join("-", compact([local.caf_prefix, var.workload, var.environment, var.location_short, var.instance])))
  reserved_prefix_limits = {
    AzureBastionSubnet            = 26
    AzureFirewallSubnet           = 26
    AzureFirewallManagementSubnet = 26
    GatewaySubnet                 = 27
  }
  reserved = contains(keys(local.reserved_prefix_limits), coalesce(var.name_override, "unset"))
  name     = var.name_override == null ? local.generated_name : (local.reserved ? var.name_override : lower(var.name_override))
}
