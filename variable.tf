variable "resource_name" {
  type        = string
  default     = "azrgvarname_EU"
  description = "this is name of Rg"
}

variable "resource_location" {
  type    = string
  default = "East US"
}

variable "vnet_name" {
  type        = string
  default     = "shivvnetname"
  description = "ths is vnet"
}
variable "vnet_add_spc" {
  type        = list(string)
  default     = ["10.0.0.0/16"]
  description = "this is vnet"

}

variable "az_subnt_name" {
  type        = string
  default     = "azsubnetname"
  description = "this is subnet"

}

variable "az_subnt_addpref" {
  type        = list(string)
  default     = ["10.0.1.0/24"]
  description = "this is subnet add pref"

}

variable "nsgname" {
  type        = string
  default     = "shivnsgname"
  description = "this is nsg name"
}

variable "nicname" {
  type        = string
  default     = "shivnicname"
  description = "this is nic"

}

variable "pubip" {
  type        = string
  default     = "shivazpublicipname"
  description = "this is public ip"
}


variable "vmname" {
  type        = string
  default     = "shivvmname"
  description = "this is virtual machine"

}

variable "agent_pool_name" {
  type        = string
  default     = "azrmagentpoolname"
  description = "this is agentpool"

}