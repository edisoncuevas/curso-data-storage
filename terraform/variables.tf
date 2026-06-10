variable "resource_group_name" {
  description = "Nombre del resource group"
  type        = string
  default     = "rg-pipeline-demo"
}

variable "location" {
  description = "Región de Azure donde se crean los recursos"
  type        = string
  default     = "eastus2"
}

variable "storage_account_name" {
  description = "Nombre de la storage account (3-24 caracteres, solo minúsculas y números, único globalmente)"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.storage_account_name))
    error_message = "El nombre debe tener entre 3 y 24 caracteres, solo minúsculas y números."
  }
}

variable "storage_account_tier" {
  description = "Tier de la storage account (Standard o Premium)"
  type        = string
  default     = "Standard"

  validation {
    condition     = contains(["Standard", "Premium"], var.storage_account_tier)
    error_message = "El tier debe ser Standard o Premium."
  }
}

variable "storage_replication_type" {
  description = "Tipo de replicación (LRS, GRS, ZRS, RAGRS)"
  type        = string
  default     = "LRS"
}

variable "environment" {
  description = "Ambiente de despliegue (dev, test, prod)"
  type        = string
  default     = "dev"
}

variable "tags" {
  description = "Tags adicionales aplicados a todos los recursos"
  type        = map(string)
  default     = {}
}
