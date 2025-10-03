
terraform {
  ##Argument start
  required_providers {              #required provider block
    azurerm = {                     #'= sign denotes argument
      source  = "hashicorp/azurerm" #'= sign denotes argument. This tells the source to be fetched from
      version = "4.43.0"            #'= sign denotes argument. ~> to specify if the version should be near about  
    }
  }
  ##Argument end 
}
provider "azurerm" {
  features {
    ## To enable the features of the resources
  }
  subscription_id = "fda836c0-5132-4817-a22a-6e3f8ef752a6"
  # Configuration options
}
resource "azurerm_resource_group" "az_rg_var" {
  name     = var.resource_name
  location = var.resource_location
}

resource "azurerm_virtual_network" "shivazurevnet" {
  name                = var.vnet_name
  location            = azurerm_resource_group.az_rg_var.location
  resource_group_name = azurerm_resource_group.az_rg_var.name
  address_space       = var.vnet_add_spc
}

resource "azurerm_subnet" "azsubnet" {
  name                 = var.az_subnt_name
  resource_group_name  = azurerm_resource_group.az_rg_var.name
  virtual_network_name = azurerm_virtual_network.shivazurevnet.name
  address_prefixes     = var.az_subnt_addpref
}



resource "azurerm_network_security_group" "shivaznsg" {
  name                = var.nsgname
  location            = azurerm_resource_group.az_rg_var.location
  resource_group_name = azurerm_resource_group.az_rg_var.name

  security_rule {
    name                       = "test123"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  tags = {
    environment = "Production"
  }
}


resource "azurerm_network_interface" "shivnic" {
  name                = var.nicname
  location            = azurerm_resource_group.az_rg_var.location
  resource_group_name = azurerm_resource_group.az_rg_var.name

  ip_configuration {
    name      = "internal"
    subnet_id = azurerm_subnet.azsubnet.id
    /* if we are refering the subnet file from other location then we 
    need to refer to data block  and do explicit dependency. Data block doesnot create any resources
    */
    private_ip_address_allocation = "Dynamic"
  }
}



resource "azurerm_public_ip" "shivazpublicip" {
  name                = var.pubip
  resource_group_name = azurerm_resource_group.az_rg_var.name
  location            = azurerm_resource_group.az_rg_var.location
  allocation_method   = "Static"

  tags = {
    environment = "Production"
  }
}


resource "azurerm_subnet_network_security_group_association" "nsgasssubnt" {
  subnet_id                 = azurerm_subnet.azsubnet.id
  network_security_group_id = azurerm_network_security_group.shivaznsg.id
}


resource "azurerm_network_interface_security_group_association" "nsg_ascn_nic" {
  network_interface_id      = azurerm_network_interface.shivnic.id
  network_security_group_id = azurerm_network_security_group.shivaznsg.id
}


resource "azurerm_virtual_machine" "shiv_az_vm" {
  name                  = var.vmname
  location              = azurerm_resource_group.az_rg_var.location
  resource_group_name   = azurerm_resource_group.az_rg_var.name
  network_interface_ids = [azurerm_network_interface.shivnic.id]
  vm_size               = "Standard_A1_v2"

  # Uncomment this line to delete the OS disk automatically when deleting the VM
  delete_os_disk_on_termination = true

  # Uncomment this line to delete the data disks automatically when deleting the VM
  delete_data_disks_on_termination = true

  storage_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }
  storage_os_disk {
    name              = "myosdisk1"
    caching           = "ReadWrite"
    create_option     = "FromImage"
    managed_disk_type = "Standard_LRS"
  }
  os_profile {
    computer_name  = "hostname"
    admin_username = "testadmin"
    admin_password = "Password1234!"
  }
  os_profile_linux_config {
    disable_password_authentication = false
  }
  tags = {
    environment = "staging"
  }
}

