variable "environment" {
  description = "Entorno de despliegue (dev, test, prod)"
  type        = string
  validation {
    condition = contains(["dev", "test", "prod"], var.environment)
    error_message = "El entorno debe ser dev, test o prod."
  }
}

variable "location" {
  description = "Región de Azure"
  type        = string
  default     = "East US"  # Generalmente más económica
}

variable "app_version" {
  description = "Versión de la aplicación"
  type        = string
  default     = "1.0.0"
}

variable "tags" {
  description = "Tags comunes para todos los recursos"
  type        = map(string)
  default = {
    Project     = "HolaMundo"
    Environment = ""
    ManagedBy   = "Terraform"
    CostCenter  = "DevOps"
  }
}
