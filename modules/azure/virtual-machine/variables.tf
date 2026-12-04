variable "name" {
  description = "Name of the resource"
  type        = string
  
}

variable "resource_group_name" {
    description = "Name of the resource group"
    type        = string
  
}
variable "location" {
    description = "Location of the resource"
    type        = string

}
variable "size" {
    description = "Size of the virtual machine"
    type        = string
  
}
variable "admin_username" {
    description = "Admin username for the virtual machine"
    type        = string
  
}
variable "admin_password" {
    description = "Admin password for the virtual machine"
    type        = string
    sensitive   = true  
}  
variable "computer_name" {
    description = "Computer name for the virtual machine"
    type        = string
  
}
variable "disable_password_authentication" {
    description = "Disable password authentication for the virtual machine"
    type        = bool
    default     = false
}
variable "caching" {
    description = "Caching type for the OS disk"
    type        = string
}       
variable "storage_account_type" {
    description = "Storage account type for the OS disk"
    type        = string
}
variable "disk_size_gb" {
    description = "Size of the OS disk in GB"
    type        = number
    default     = 30
}
variable "write_accelerator_enabled" {
    description = "Enable write accelerator for the OS disk"
    type        = bool
    default     = false
}
variable "managed_disk_type" {
    description = "Managed disk type for the OS disk"
    type        = string
    default     = "Standard_LRS"
}
variable "encryption_enabled" {
    description = "Enable encryption for the OS disk"   
    type        = bool
    default     = false
}
variable "managed_disk_type" {
    description = "Managed disk type for the OS disk"
    type        = string
    default     = "Standard_LRS"
  
}
variable "encryption_enabled" {
    description = "Enable encryption for the OS disk"
    type        = bool
    default     = false
  
}
variable "disk_encryption_key_secret_url" {
    description = "Secret URL for the disk encryption key"
    type        = string
    default     = ""
}
variable "disk_encryption_key_source_vault_id" {
    description = "Source vault ID for the disk encryption key"
    type        = string
    default     = ""
  
}
variable "publisher" {
    description = "Publisher of the source image"
    type        = string
  
}
variable "offer" {
    description = "Offer of the source image"
    type        = string
  
}
variable "sku" {
    description = "SKU of the source image"
    type        = string    
}
variable "version" {
    description = "Version of the source image"
    type        = string
    default     = "latest"
}
variable "custom_data" {
    description = "Custom data for the virtual machine"
    type        = string
    default     = ""
}
variable "tags" {
    description = "Tags for the virtual machine"
    type        = map(string)
    default     = {}
}