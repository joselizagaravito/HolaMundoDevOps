terraform {
  required_version = ">= 1.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }
  backend "azurerm" {
    # Se configurará dinámicamente en el pipeline
  }
}

provider "azurerm" {
  features {
    key_vault {
      purge_soft_delete_on_destroy = true
    }
  }
}

# Data sources para obtener información actual
data "azurerm_client_config" "current" {}

# Resource Group principal
resource "azurerm_resource_group" "main" {
  name     = "rg-holamundo-${var.environment}"
  location = var.location
  
  tags = var.tags
}

# Storage Account para datos de aplicación
resource "azurerm_storage_account" "app_storage" {
  name                     = "stholamundo${var.environment}${random_string.storage_suffix.result}"
  resource_group_name      = azurerm_resource_group.main.name
  location                = azurerm_resource_group.main.location
  account_tier             = "Standard"
  account_replication_type = "LRS"  # Más económico
  
  tags = var.tags
}

# Random string para hacer únicos los nombres de storage
resource "random_string" "storage_suffix" {
  length  = 4
  special = false
  upper   = false
}

# App Service Plan compartido
resource "azurerm_service_plan" "main" {
  count               = var.environment == "dev" ? 1 : 0  # Solo crear en dev, reutilizar en otros
  name                = "asp-holamundo-shared"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  
  os_type  = "Linux"
  sku_name = "B1"  # Basic B1 - $15/mes aprox
  
  tags = var.tags
}

# Data source para obtener el App Service Plan existente si no es dev
data "azurerm_service_plan" "existing" {
  count               = var.environment != "dev" ? 1 : 0
  name                = "asp-holamundo-shared"
  resource_group_name = "rg-holamundo-dev"  # Debe existir primero el entorno dev
}

# Key Vault para secretos 
resource "azurerm_key_vault" "main" {
  name                = "kv-holamundo-${var.environment}-${random_string.storage_suffix.result}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  tenant_id           = data.azurerm_client_config.current.tenant_id
  
  sku_name = "standard"
  
  access_policy {
    tenant_id = data.azurerm_client_config.current.tenant_id
    object_id = data.azurerm_client_config.current.object_id
    
    secret_permissions = [
      "Get",
      "List",
      "Set",
      "Delete",
      "Recover",
      "Backup",
      "Restore",
      "Purge"
    ]
  }
  
  tags = var.tags
}

# App Service para la aplicación Java
resource "azurerm_linux_web_app" "main" {
  name                = "app-holamundo-${var.environment}"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  service_plan_id     = var.environment == "dev" ? azurerm_service_plan.main[0].id : data.azurerm_service_plan.existing[0].id
  
  site_config {
    always_on = false  # Para ahorrar costos
    
    application_stack {
      java_version = "17"
    }
  }
  
  app_settings = {
    "SPRING_PROFILES_ACTIVE" = var.environment
    "APP_ENVIRONMENT"        = var.environment
    "APP_VERSION"           = var.app_version
    "STORAGE_CONNECTION"    = azurerm_storage_account.app_storage.primary_connection_string
  }
  
  connection_string {
    name  = "DefaultConnection"
    type  = "Custom"
    value = azurerm_storage_account.app_storage.primary_connection_string
  }
  
  tags = var.tags
}
