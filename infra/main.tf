terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.110"
    }
  }
}

provider "azurerm" {
  features {}
  skip_provider_registration = true
}

variable "acr_username" {
  type      = string
  sensitive = true
}

variable "acr_password" {
  type      = string
  sensitive = true
}

variable "image_tag" {
  type    = string
  default = "latest"
}

resource "azurerm_resource_group" "prod" {
  name     = "rg-terraform-prod-v3"
  location = "North Europe"
}

resource "azurerm_log_analytics_workspace" "logs" {
  name                = "law-devops-prod-01"
  location            = azurerm_resource_group.prod.location
  resource_group_name = azurerm_resource_group.prod.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
}

resource "azurerm_container_app_environment" "env" {
  name                       = "cae-devops-prod-01"
  location                   = azurerm_resource_group.prod.location
  resource_group_name        = azurerm_resource_group.prod.name
  log_analytics_workspace_id = azurerm_log_analytics_workspace.logs.id
}

resource "azurerm_container_app" "api" {
  name                         = "ca-enterprise-api"
  container_app_environment_id = azurerm_container_app_environment.env.id
  resource_group_name          = azurerm_resource_group.prod.name
  revision_mode                = "Single"

  registry {
    server               = "heimdellofheaven.azurecr.io"
    username             = var.acr_username
    password_secret_name = "acr-pwd"
  }

  secret {
    name  = "acr-pwd"
    value = var.acr_password
  }

  template {
    min_replicas = 1
    max_replicas = 3

    container {
      name   = "enterprise-api"
      image  = "heimdellofheaven.azurecr.io/enterprise-api:${var.image_tag}"
      cpu    = 0.25
      memory = "0.5Gi"

      env {
        name  = "APP_ENV"
        value = "production"
      }

      env {
        name  = "APP_VERSION"
        value = var.image_tag
      }

      liveness_probe {
        transport = "HTTP"
        port      = 8000
        path      = "/health"
      }
    }
  }

  ingress {
    external_enabled = true
    target_port      = 8000
    traffic_weight {
      latest_revision = true
      percentage      = 100
    }
  }
}

output "live_api_url" {
  value = "https://${azurerm_container_app.api.ingress[0].fqdn}"
}
