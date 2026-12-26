resource "azurerm_virtual_network" "vnt" {
    for_each = var.vnet
    name = each.value.vnet_name
    location = each.value.location
    resource_group_name = each.value.rgn
    address_space = each.value.as
}