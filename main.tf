terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.100"
    }
  }
}

provider "azurerm" {
  features {}
}

variable "resource_group_name" {}
variable "location" { default = "westeurope" }
variable "site_name" {}
variable "custom_domain" {} # e.g. www.ekong.xyz

resource "azurerm_resource_group" "rg" {
  name     = var.resource_group_name
  location = var.location
}

resource "azurerm_static_web_app" "site" {
  name                = var.site_name
  resource_group_name = azurerm_resource_group.rg.name
  location            = var.location
  sku_tier            = "Free"
  sku_size            = "Free"

  # GitHub Actions wiring:
  repository_url = "https://github.com/ekongsimpson/azure-sasp"
  branch         = "main"
  app_location   = "/"
  output_location = "dist"
}

resource "azurerm_static_web_app_custom_domain" "custom" {
  static_web_app_id = azurerm_static_web_app.site.id
  domain_name       = var.custom_domain
  validation_type   = "dns-txt-token"
}

output "swa_default_hostname" {
  value = azurerm_static_web_app.site.default_host_name
}

output "dns_validation_token" {
  value = azurerm_static_web_app_custom_domain.custom.validation_token
}
