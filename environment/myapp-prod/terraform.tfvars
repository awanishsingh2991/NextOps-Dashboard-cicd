rgs = {
  rg1 = {
    rg_name  = "rg-myapp-prod"
    location = "centralus"
  }
}
stgacc = {
  stgacc1 = {
    name                     = "ststgmyappprod01"
    rgn                      = "rg-myapp-prod"
    location                 = "centralus"
    account_tier             = "Standard"
    account_replication_type = "LRS"
    container_name           = "stgcontainer1"
    container_access_type    = "private"
    blob_name                = "stgblob_prod1"
  }
}
vnet = {
  vnet1 = {
    vnet_name = "vnet-myapp-prod"
    location  = "centralus"
    rgn       = "rg-myapp-prod"
    as        = ["10.0.0.0/16"]
  }
}
subnet = {
  subnet1 = {
    subnet_name = "subnet-myapp-prod"
    location    = "centralus"
    rgn         = "rg-myapp-prod"
    vnet_name   = "vnet-myapp-prod"
    ap          = ["10.0.0.0/24"]
  }
}
nic = {
  nic1 = {
    nic_name       = "nic-myapp-prod"
    location       = "centralus"
    rgn            = "rg-myapp-prod"
    subnet_name    = "subnet-myapp-prod"
    vnet_name      = "vnet-myapp-prod"
    ip-name        = "ipconfig1"
    pip_name       = "pip-myapp-prod"
    pip_allocation = "Dynamic"
  }
}
publicip = {
  pip1 = {
    pib_ip   = "pip-myapp-prod"
    location = "centralus"
    rgn      = "rg-myapp-prod"
    amethod  = "Static"
  }
}
nsg = {
  nsg1 = {
    nsg_name        = "nsg-myapp-prod"
    location        = "centralus"
    rgn             = "rg-myapp-prod"
    sec_name1       = "AllowSSH"
    priority        = 100
    dest_port_range = "22"
  }
  nsg2 = {
    nsg_name        = "nsg-myapp-prod"
    location        = "centralus"
    rgn             = "rg-myapp-prod"
    sec_name1       = "AllowHTTP"
    priority        = "110"
    dest_port_range = "80"
  }
}
associates = {
  frontend = {
    nic_name = "nic-myapp-prod"
    nsg_name = "nsg-myapp-prod"
    rgn      = "rg-myapp-prod"
  }
}
subnic = {
  subnic1 = {
    nic_name    = "nic-myapp-prod"
    subnet_name = "subnet-myapp-prod"
    vnet_name   = "vnet-myapp-prod"
    rgn         = "rg-myapp-prod"
  }
}
virtmach = {
  vm1 = {
    virt_name      = "vm-myapp-prod"
    location       = "centralus"
    rgn            = "rg-myapp-prod"
    size           = "Standard_D2alds_v7"
    adimn_user     = "vm-myapp-prod1"
    admin_password = "Password123"
    nic_name       = "nic-myapp-prod"
  }
}