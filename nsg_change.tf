# 给VM1的NSG新增规则：允许访问Prometheus（9090端口）
resource "azurerm_network_security_rule" "allow_prometheus" {
  name                       = "Allow-Prometheus"
  priority                   = 102
  direction                  = "Inbound"
  access                     = "Allow"
  protocol                   = "Tcp"
  source_port_range          = "*"
  destination_port_range     = "9090"
  source_address_prefix      = "0.0.0.0/0"  # 生产环境限制为你的IP
  destination_address_prefix = "*"
  network_security_group_name = azurerm_network_security_group.vm_nsg.name
  resource_group_name        = azurerm_resource_group.ops_demo_rg.name
}