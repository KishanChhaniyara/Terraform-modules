variable "name" {
    type = string
    description = "Something weird"
  
}

variable "resource_group_name" {
    type = string
    description = "something here"
  
}
variable "location" {
    type = string
    description = "something here"
  
}

variable "address_space" {
    type = string
    description = "something here"
  
}
variable "subnets" {
  description = "Map of subnets"
  type = map(object({
    address_prefix = string
    name           = string
  }))
}


variable "id" {
    type = string
    description = "string"
  
}

variable "tags" {
    type = map(string)
    description = "something here"
  
}