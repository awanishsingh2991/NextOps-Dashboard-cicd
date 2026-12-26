resource "azurerm_subnet" "subnets" {
    for_each = var.subnet
    name =  each.value.subnet_name
    resource_group_name = each.value.rgn
    virtual_network_name = each.value.vnet_name
    address_prefixes = each.value.ap  
}