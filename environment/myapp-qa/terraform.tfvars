rgs = {
  rg1 = {
    rg_name  = "rg-myapp-qa"
    location = "centralus"
  }
}
stgacc = {
  stgacc1 = {
    name                     = "ststgmyappqa01"
    rgn                      = "rg-myapp-qa"
    location                 = "centralus"
    account_tier             = "Standard"
    account_replication_type = "LRS"
    container_name           = "stgcontainer1"
    container_access_type    = "private"
    blob_name                = "stgblob_qa1"
  }
}
vnet = {
  vnet1 = {
    vnet_name = "vnet-myapp-qa"
    location  = "centralus"
    rgn       = "rg-myapp-qa"
    as        = ["10.0.0.0/16"]
  }
}
subnet = {
  subnet1 = {
    subnet_name = "subnet-myapp-qa"
    location    = "centralus"
    rgn         = "rg-myapp-qa"
    vnet_name   = "vnet-myapp-qa"
    ap          = ["10.0.0.0/24"]
  }
}
nic = {
  nic1 = {
    nic_name       = "nic-myapp-qa"
    location       = "centralus"
    rgn            = "rg-myapp-qa"
    subnet_name    = "subnet-myapp-qa"
    vnet_name      = "vnet-myapp-qa"
    ip-name        = "ipconfig1"
    pip_name       = "pip-myapp-qa"
    pip_allocation = "Dynamic"
  }
}
publicip = {
  pip1 = {
    pib_ip   = "pip-myapp-qa"
    location = "centralus"
    rgn      = "rg-myapp-qa"
    amethod  = "Static"
  }
}
nsg = {
  nsg1 = {
    nsg_name            = "nsg-myapp-dev"
    location            = "eastus"
    rgn                 = "rg-myapp-dev"
    sec_name1          = "AllowSSH"
    priority1           = 100
    dest_port_range1    = "22"
    sec_name2          = "AllowHTTP"
    priority2           = 110
    dest_port_range2     = "80"
  }
}
associates = {
  frontend = {
    nic_name = "nic-myapp-qa"
    nsg_name = "nsg-myapp-qa"
    rgn      = "rg-myapp-qa"
  }
}
subnic = {
  subnic1 = {
    nic_name    = "nic-myapp-qa"
    subnet_name = "subnet-myapp-qa"
    vnet_name   = "vnet-myapp-qa"
    rgn         = "rg-myapp-qa"
  }
}
virtmach = {
  vm1 = {
    virt_name      = "vm-myapp-qa"
    location       = "centralus"
    rgn            = "rg-myapp-qa"
    size           = "Standard_D2alds_v7"
    adimn_user     = "vm-myapp-qa1"
    admin_password = "Password123"
    nic_name       = "nic-myapp-qa"
  }
}