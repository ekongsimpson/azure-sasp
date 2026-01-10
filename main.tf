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


resource "azurerm_resource_group" "rg" {
  name     = "rg-static-site"
  location = "westeurope"
}

resource "azurerm_static_web_app" "site" {
  name                = "swa-cheap-static"
  resource_group_name = azurerm_resource_group.rg.name
  location            = "westeurope"
  sku_tier            = "Free"
  sku_size            = "Free"
}

resource "azurerm_static_web_app_custom_domain" "custom" {
  static_web_app_id = azurerm_static_web_app.site.id
  domain_name       = "static.ekong.xyz"
  validation_type   = "dns-txt-token"
}

output "swa_default_hostname" {
  value = azurerm_static_web_app.site.default_host_name
}

output "dns_validation_token" {
  value = azurerm_static_web_app_custom_domain.custom.validation_token
  sensitive = true
}

output "swa_api_key" {
  value     = azurerm_static_web_app.site.api_key
  sensitive = true
}
