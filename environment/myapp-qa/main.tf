module "rgs" {
  source = "../../module/resource_group"
  rgs    = var.rgs
}
module "stgacc" {
  depends_on = [module.rgs]
  source = "../../module/storage-container"
  stgacc     = var.stgacc
}
module "vnet" {
  depends_on = [module.rgs]
  source     = "../../module/virtual_network"
  vnet       = var.vnet
}
module "subnet" {
  depends_on = [module.vnet]
  source     = "../../module/subnet"
  subnet     = var.subnet
}
module "pubip" {
  depends_on = [module.rgs]
  source     = "../../module/public_ip"
  publicip   = var.publicip
}
module "nic" {
  depends_on = [module.subnet, module.pubip]
  source     = "../../module/network_interface"
  nic        = var.nic
}

module "nsg" {
  depends_on = [module.rgs]
  source     = "../../module/security_group"
  nsg        = var.nsg
}
module "associate" {
  source     = "../../module/resource_association"
  associates = var.associates
  depends_on = [module.nic, module.nsg]
}
module "subnic" {
  depends_on = [module.nic, module.subnet]
  source     = "../../module/data_nic_subnet"
  subnic     = var.subnic
}
module "virtmach" {
  depends_on = [module.nic, module.pubip]
  source     = "../../module/linux_vm"
  virtmach   = var.virtmach
}