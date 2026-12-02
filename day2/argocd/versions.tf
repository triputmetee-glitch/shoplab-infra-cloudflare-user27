terraform {
  required_version = ">= 1.10"

  required_providers {
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.17"
    }
  }

  backend "azurerm" {
    use_azuread_auth = true
  }
}

# หมายเหตุ: VS Code อาจขีดเส้นแดงใต้ kubernetes { เพราะ extension อ่าน schema ของ helm 3.x
# คอร์สล็อก helm ~> 2.17 ซึ่งใช้แบบ block นี้ ถ้า terraform validate ผ่านก็ถูกต้อง
provider "helm" {
  kubernetes {
    config_path = var.kubeconfig
  }
}
