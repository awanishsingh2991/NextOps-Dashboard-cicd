resource "azurerm_network_interface_security_group_association" "name" {
  for_each = var.associates
    network_interface_id      = data.azurerm_network_interface.nicname[each.key].id
    network_security_group_id = data.azurerm_network_security_group.name[each.key].id
}

data "azurerm_network_interface" "nicname" {
  for_each            = var.associates
  name                = each.value.nic_name
  resource_group_name = each.value.rgn
}

data "azurerm_network_security_group" "name" {
  for_each            = var.associates
  name                = each.value.nsg_name
  resource_group_name = each.value.rgn
}