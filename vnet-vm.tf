# 4. 创建虚拟网络（指定192.168.225.0/24网段）
resource "azurerm_virtual_network" "ops_vnet" {
  name                = "tf-ops-demo-vnet"
  address_space       = ["192.168.225.0/24"]  # 你的指定网段
  location            = azurerm_resource_group.ops_demo_rg.location
  resource_group_name = azurerm_resource_group.ops_demo_rg.name
}

# 5. 创建子网（从VNet网段划分，/24可拆分为多个/27子网，这里先用/24）
resource "azurerm_subnet" "ops_subnet" {
  name                 = "tf-ops-demo-subnet"
  resource_group_name  = azurerm_resource_group.ops_demo_rg.name
  virtual_network_name = azurerm_virtual_network.ops_vnet.name
  address_prefixes     = ["192.168.225.0/24"]  # 和VNet网段一致（测试用，生产建议拆分子网）
}

# 6. 创建公网IP（虚拟机需要SSH登录，必须配公网IP）
resource "azurerm_public_ip" "vm_public_ip" {
  name                = "tf-ops-vm-public-ip"
  location            = azurerm_resource_group.ops_demo_rg.location
  resource_group_name = azurerm_resource_group.ops_demo_rg.name
  allocation_method   = "Static"  # 静态IP，方便后续运维访问
  sku                 = "Standard"
}

# 7. 创建网络安全组（允许SSH登录，后续装Ansible需要）
resource "azurerm_network_security_group" "vm_nsg" {
  name                = "tf-ops-vm-nsg"
  location            = azurerm_resource_group.ops_demo_rg.location
  resource_group_name = azurerm_resource_group.ops_demo_rg.name

  # 允许SSH（22端口）访问（生产建议限制源IP，测试用0.0.0.0/0）
  security_rule {
    name                       = "Allow-SSH"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "0.0.0.0/0"  # 生产环境改为你的公网IP
    destination_address_prefix = "*"
  }

  # 允许出站所有流量（装软件需要联网）
  security_rule {
    name                       = "Allow-Outbound-All"
    priority                   = 101
    direction                  = "Outbound"
    access                     = "Allow"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

# 8. 关联NSG到子网（让虚拟机继承安全规则）
resource "azurerm_subnet_network_security_group_association" "nsg_assoc" {
  subnet_id                 = azurerm_subnet.ops_subnet.id
  network_security_group_id = azurerm_network_security_group.vm_nsg.id
}

# 9. 创建网络接口（关联VNet、子网、公网IP、NSG）
resource "azurerm_network_interface" "vm_nic" {
  name                = "tf-ops-vm-nic"
  location            = azurerm_resource_group.ops_demo_rg.location
  resource_group_name = azurerm_resource_group.ops_demo_rg.name

  ip_configuration {
    name                          = "tf-ops-vm-ipconfig"
    subnet_id                     = azurerm_subnet.ops_subnet.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.vm_public_ip.id
  }
}

# 10. 创建Linux虚拟机（Ubuntu 22.04，适合装Ansible等运维工具）
resource "azurerm_linux_virtual_machine" "ops_vm" {
  name                = "tf-ops-demo-vm"
  resource_group_name = azurerm_resource_group.ops_demo_rg.name
  location            = azurerm_resource_group.ops_demo_rg.location
  size                = "Standard_D2s_v3"  # 2核4G，足够运行Ansible/terraform等工具
  admin_username      = "opsadmin"  # 运维管理员账号
  admin_password      = "beifu123456!@#"
  network_interface_ids = [azurerm_network_interface.vm_nic.id]

  # 操作系统：Ubuntu 22.04 LTS（Azure中国区镜像）
  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Premium_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  # 启用SSH登录（必开，否则无法连接）
  disable_password_authentication = false

  # 可选：自定义数据（创建VM时自动执行脚本，比如预装依赖）
  # 这里先留空，后续可以加Ansible安装脚本
  # custom_data = base64encode(file("install_ansible.sh"))
}

# 输出关键信息（运维必备）
output "vm_public_ip" {
  value = azurerm_public_ip.vm_public_ip.ip_address  # 虚拟机公网IP
}
output "vm_ssh_command" {
  value = "ssh opsadmin@${azurerm_public_ip.vm_public_ip.ip_address}"  # SSH登录命令
}
output "vnet_address_space" {
  value = azurerm_virtual_network.ops_vnet.address_space  # 虚拟网络网段
}