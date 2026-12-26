resource "azurerm_network_security_group" "secgr" {
  for_each = var.nsg
  name = each.value.nsg_name
  location = each.value.location
  resource_group_name = each.value.rgn

  security_rule  {
    name                       = each.value.sec_name1
    priority                   = each.value.priority
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = each.value.dest_port_range   
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}