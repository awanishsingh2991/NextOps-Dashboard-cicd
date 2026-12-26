resource "azurerm_network_interface" "nic" {
    for_each = var.nic
    name = each.value.nic_name
    location = each.value.location
    resource_group_name = each.value.rgn

    ip_configuration {
      name = each.value.ip-name
      subnet_id = data.azurerm_subnet.name[each.key].id
      private_ip_address_allocation = each.value.pip_allocation
      public_ip_address_id = data.azurerm_public_ip.pip[each.key].id
    }
}

data "azurerm_subnet" "name" {
  for_each = var.nic
  name = each.value.subnet_name
  virtual_network_name = each.value.vnet_name
  resource_group_name = each.value.rgn
}

data "azurerm_public_ip" "pip" {
  for_each = var.nic
  name = each.value.pip_name
  resource_group_name = each.value.rgn
}
