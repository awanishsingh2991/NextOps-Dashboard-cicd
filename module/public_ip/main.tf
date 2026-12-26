resource "azurerm_public_ip" "pipname" {
    for_each = var.publicip
    name = each.value.pib_ip
    location = each.value.location
    resource_group_name = each.value.rgn
    allocation_method = each.value.amethod
  
}