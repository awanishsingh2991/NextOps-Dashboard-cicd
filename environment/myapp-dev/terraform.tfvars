rgs = {
  rg1 = {
    rg_name  = "rg-myapp-dev"
    location = "eastus"
  }
}
stgacc = {
  stgacc1 = {
    name                     = "ststgmyappdev01"
    rgn      = "rg-myapp-dev"
    location                 = "eastus"
    account_tier             = "Standard"
    account_replication_type = "LRS"
    container_name           = "stgcontainer1"
    container_access_type    = "private"
    blob_name                = "stgblob_dev1"
  }
}
vnet = {
  vnet1 = {
    vnet_name     = "vnet-myapp-dev"
    location      = "eastus"
    rgn = "rg-myapp-dev"
    as= ["10.0.0.0/16"]
  }
}
subnet = {
  subnet1 = {
    subnet_name          = "subnet-myapp-dev"
    location             = "eastus"
    rgn = "rg-myapp-dev"
    vnet_name = "vnet-myapp-dev"
    ap   = ["10.0.0.0/24"]
  }
}
nic = {
  nic1 = {
    nic_name            = "nic-myapp-dev"
    location            = "eastus"
    rgn = "rg-myapp-dev"
    subnet_name         = "subnet-myapp-dev"
    vnet_name           = "vnet-myapp-dev"
    ip-name             = "ipconfig1"
    pip_name            = "pip-myapp-dev"
    pip_allocation = "Dynamic"
  }
}
publicip = {
  pip1 = {
    pib_ip   = "pip-myapp-dev"
    location = "eastus"
    rgn      = "rg-myapp-dev"
    amethod  = "Static"
  }
}
nsg = {
  nsg1 = {
    nsg_name            = "nsg-myapp-dev"
    location            = "eastus"
    rgn                 = "rg-myapp-dev"
    sec_name1          = "AllowSSH"
    priority            = 100
    dest_port_range     = "22"
  }
  nsg2= {
    nsg_name            = "nsg-myapp-dev"
    location            = "eastus"
    rgn                 = "rg-myapp-dev"
    sec_name1          = "AllowHTTP"
    priority            = "110"
    dest_port_range     = "80"
  }
}
associates = {
  frontend = {
    nic_name = "nic-myapp-dev"
    nsg_name = "nsg-myapp-dev"
    rgn      = "rg-myapp-dev"
  }
}
subnic = {
  subnic1 = {
    nic_name            = "nic-myapp-dev"
    subnet_name        = "subnet-myapp-dev"
    vnet_name          = "vnet-myapp-dev"
    rgn                = "rg-myapp-dev"
  }
}
virtmach = {
  vm1 = {
    virt_name      = "vm-myapp-dev"
    location       = "eastus"
    rgn            = "rg-myapp-dev"
    size           = "Standard_D2alds_v7"
    adimn_user     = "vm-myapp-dev1"
    admin_password = "Password123"
    nic_name       = "nic-myapp-dev"
  }
}