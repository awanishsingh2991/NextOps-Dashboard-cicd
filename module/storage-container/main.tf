resource "azurerm_storage_account" "stg" {
    for_each = var.stgacc
    name                     = each.value.name
    resource_group_name      = each.value.rgn
    location                 = each.value.location
    account_tier             = each.value.account_tier
    account_replication_type = each.value.account_replication_type 
}

resource "azurerm_storage_container" "stgcont" {
   for_each = var.stgacc
  name                  = each.value.container_name
  storage_account_id    = azurerm_storage_account.stg[each.key].id
  container_access_type = each.value.container_access_type
}

resource "azurerm_storage_blob" "stgblob" {
   for_each = var.stgacc
  name                   = each.value.blob_name
  storage_container_id = azurerm_storage_container.stgcont[each.key].id
  type                   = "Block"
}