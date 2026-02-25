# 1. 获取已存在的资源组信息（如果是新创建的，请用 resource 块）
data "azurerm_resource_group" "existing_rg" {
  name = "tf-ops-demo-rg" # 替换为你的资源组名称
}

# 2. 获取本地 VNet (VNet1) 的信息（如果是新创建的，请用 resource 块）
data "azurerm_virtual_network" "local_vnet" {
  name                = "tf-ops-demo-vnet" # 替换为你的本地 VNet 名称
  resource_group_name = data.azurerm_resource_group.existing_rg.name
}

# 3. 获取远程 VNet (VNet2) 的信息
data "azurerm_virtual_network" "remote_vnet" {
  name                = "ubt2-vnet" # 替换为你的远程 VNet 名称
  resource_group_name = "test2"     # 替换为远程 VNet 所在的资源组
}

# 4. 配置 VNet1 -> VNet2 的对等连接
resource "azurerm_virtual_network_peering" "vnet1_to_vnet2" {
  name                      = "vnet1-to-vnet2"
  resource_group_name       = data.azurerm_resource_group.existing_rg.name
  virtual_network_name      = data.azurerm_virtual_network.local_vnet.name
  remote_virtual_network_id = data.azurerm_virtual_network.remote_vnet.id

  allow_virtual_network_access = true
  allow_forwarded_traffic     = true
}

# 5. 配置 VNet2 -> VNet1 的对等连接
resource "azurerm_virtual_network_peering" "vnet2_to_vnet1" {
  name                      = "vnet2-to-vnet1"
  resource_group_name       = data.azurerm_virtual_network.remote_vnet.resource_group_name
  virtual_network_name      = data.azurerm_virtual_network.remote_vnet.name
  remote_virtual_network_id = data.azurerm_virtual_network.local_vnet.id

  allow_virtual_network_access = true
  allow_forwarded_traffic     = true
}