data "azurerm_subnet" "name" {
  for_each = var.subnic
  name = each.value.subnet_name
  virtual_network_name = each.value.vnet_name
  resource_group_name = each.value.rgn
}

data "azurerm_network_interface" "nicname" {
  for_each = var.subnic
  name = each.value.nic_name
  resource_group_name = each.value.rgn
}

