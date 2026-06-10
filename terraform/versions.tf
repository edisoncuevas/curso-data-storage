terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }

  # Backend remoto para guardar el estado (necesario para CI/CD).
  # Los valores se pasan en el pipeline con -backend-config.
  backend "azurerm" {}
}

provider "azurerm" {
  features {}
}
