variable "workload" {
  description = "Short workload or application name used in CAF naming (snet-<workload>-<environment>[-<location_short>][-<instance>])."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9](?:[a-z0-9-]*[a-z0-9])?$", lower(var.workload))) && !strcontains(var.workload, "--")
    error_message = "workload must contain only alphanumeric characters and single hyphens, and cannot start or end with a hyphen."
  }
}

variable "environment" {
  description = "Environment identifier used in CAF naming and default tags (e.g., dev, test, stg, prod)."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9](?:[a-z0-9-]*[a-z0-9])?$", lower(var.environment))) && !strcontains(var.environment, "--")
    error_message = "environment must contain only alphanumeric characters and single hyphens, and cannot start or end with a hyphen."
  }
}

variable "location_short" {
  description = "Optional short Azure region code for CAF naming (e.g., eus, eus2, wus2, weu, neu, uks, cac). Omit to keep names shorter."
  type        = string
  default     = null

  validation {
    condition     = var.location_short == null ? true : can(regex("^[a-z0-9]{2,8}$", lower(var.location_short)))
    error_message = "location_short must be 2 to 8 alphanumeric characters (e.g., eus, eus2, weu)."
  }
}

variable "instance" {
  description = "Optional instance suffix for CAF naming when deploying multiple instances (e.g., 001, 01)."
  type        = string
  default     = null

  validation {
    condition     = var.instance == null ? true : can(regex("^[a-z0-9]{1,6}$", lower(var.instance)))
    error_message = "instance must be 1 to 6 alphanumeric characters (e.g., 001)."
  }
}

variable "name_override" {
  description = "Optional snet- name or exact reserved Bastion, firewall or gateway subnet name."
  type        = string
  default     = null

  validation {
    condition = contains(keys(local.reserved_prefix_limits), coalesce(var.name_override, "unset")) ? try(
      !var.delegate_container_apps && !var.delegate_app_service && !var.delegate_dns_resolver &&
      length(var.address_prefixes) == 1 && can(cidrnetmask(var.address_prefixes[0])) &&
      tonumber(split("/", var.address_prefixes[0])[1]) <= local.reserved_prefix_limits[var.name_override], false) : (
      length(var.name_override == null ? local.generated_name : var.name_override) <= 80 &&
      can(regex("^snet-[a-z0-9]+(-[a-z0-9]+)*$", var.name_override == null ? local.generated_name : lower(var.name_override)))
    )
    error_message = "Use a valid snet- name up to 80 characters, or a dedicated undelegated IPv4 subnet sized /26 or larger for Bastion and Azure Firewall, /27 or larger for GatewaySubnet."
  }
}

variable "resource_group_name" {
  description = "Resource group name for the subnet."
  type        = string
}

variable "virtual_network_name" {
  description = "Virtual network name for the subnet."
  type        = string
}

variable "address_prefixes" {
  description = "Address prefixes for the subnet."
  type        = list(string)
}

variable "delegate_container_apps" {
  description = "Delegate container apps for the subnet."
  type        = bool
  default     = false
}



variable "delegate_app_service" {
  description = "Delegate the integration subnet to App Service."
  type        = bool
  default     = false
  nullable    = false
  validation {
    condition     = !(var.delegate_app_service && var.delegate_container_apps)
    error_message = "App Service and Container Apps require separate integration subnets."
  }
}

variable "delegate_dns_resolver" {
  description = "Delegate a dedicated IPv4 /24 through /28 subnet to Microsoft.Network/dnsResolvers."
  type        = bool
  default     = false
  nullable    = false
  validation {
    condition = !var.delegate_dns_resolver || try(
      !var.delegate_container_apps && !var.delegate_app_service && length(var.address_prefixes) == 1 &&
    can(cidrnetmask(var.address_prefixes[0])) && contains(range(24, 29), tonumber(split("/", var.address_prefixes[0])[1])), false)
    error_message = "Use a dedicated IPv4 /24 to /28 subnet without other delegations."
  }
}

variable "private_endpoint_nsg_enabled" {
  description = "Apply network security group policies to private endpoints without enabling route table policies."
  type        = bool
  default     = false
  nullable    = false
}
