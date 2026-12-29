# One state container per environment, from one block: OpenTofu reads var.env before it opens the backend.
generate_hcl "backend.tf" {
  content {
    terraform {
      backend "azurerm" {
        storage_account_name = "shipmateexample0f8e239a"
        container_name       = "${var.env}-state"
        key                  = "tfvars${terramate.stack.path.absolute}.tfstate"
      }
    }
  }
}

generate_hcl "provider.tf" {
  content {
    # OpenTofu ignores required_version in a .tf file, and tflint asks for it.
    language {
      compatible_with {
        opentofu = ">= 1.13"
      }
    }
    terraform {
      required_version = ">= 1.13"
      required_providers {
        azurerm = {
          source  = "hashicorp/azurerm"
          version = "~> 5.16"
        }
      }
    }
    provider "azurerm" {
      # The storage account refuses its shared keys, so blobs are reached with the job's login.
      storage_use_azuread = true
      features {}
    }
  }
}
