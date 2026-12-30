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

run "caf_name" {
  command = plan
  assert {
    condition     = local.name == "snet-orders-dev-eus-01"
    error_message = "Failed caf name check."
  }
}

run "optional_components" {
  command = plan
  variables {
    location_short = null
    instance       = null
  }
  assert {
    condition     = local.name == "snet-orders-dev"
    error_message = "Failed optional components check."
  }
}

run "reject_invalid_workload" {
  command = plan
  variables { workload = "bad--name" }
  expect_failures = [var.workload]
}

run "reject_wrong_prefix" {
  command = plan
  variables { name_override = "wrong-orders-dev" }
  expect_failures = [var.name_override]
}

run "reject_oversized_name" {
  command = plan
  variables { workload = format("%0130d", 1) }
  expect_failures = [var.name_override]
}
