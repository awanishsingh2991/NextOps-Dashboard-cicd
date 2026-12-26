data "azurerm_network_interface" "nic" {
  for_each            = var.virtmach
  name                = each.value.nic_name
  resource_group_name = each.value.rgn
}


resource "azurerm_linux_virtual_machine" "vm" {
    for_each = var.virtmach
    name = each.value.virt_name
    location = each.value.location
    resource_group_name = each.value.rgn
    size = each.value.size
    admin_username = each.value.adimn_user
    admin_password = each.value.admin_password
    disable_password_authentication = false
    network_interface_ids = [data.azurerm_network_interface.nic[each.key].id]

    
    os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }
    }   
