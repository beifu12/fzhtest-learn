# 1. 指定Terraform版本和Azure Provider依赖（固定模板）
terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"  # Azure官方Provider
      version = "~> 4.0"             # 兼容的稳定版本，避免版本兼容问题
    }
  }
}

# 2. 配置Azure中国区Provider（核心！必须指定environment = "china"）
provider "azurerm" {
  environment = "china"  # 关键：锁定Azure中国区，而非全球版
  features {}            # AzureRM v3+必须的空块，无需修改
}

# 3. 定义要创建的资源：Azure中国区资源组（最基础的运维资源）
resource "azurerm_resource_group" "ops_demo_rg" {
  name     = "tf-ops-demo-rg" 
  location = "chinanorth3"
}

# 4. 输出资源信息（部署后能直接看到结果，方便验证）
output "resource_group_name" {
  value = azurerm_resource_group.ops_demo_rg.name  # 输出资源组名称
}
output "resource_group_location" {
  value = azurerm_resource_group.ops_demo_rg.location  # 输出资源组区域
}