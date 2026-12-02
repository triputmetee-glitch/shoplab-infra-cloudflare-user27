# Day 3 · Part A ขั้น A.1: Terraform สร้างเครื่อง web + db (Ansible เป็นคนติดตั้งซอฟต์แวร์)
# ใช้ module shop_network และ shop_vm ที่ใช้มาตั้งแต่ Day 1

# TODO 1 locals: name = "shop-${var.student_id}-day3"
#                ssh  = { port = 22, source = var.admin_cidr }   (rule SSH เฉพาะ IP ของ Codespace)

# TODO 2 data "azurerm_resource_group" "student"

# TODO 3 module "network" (../../modules/shop_network) address_space = "10.<student_num>.0.0/16"

# TODO 4 module "web" (../../modules/shop_vm)
#   role = "web", instance_names = ["web"], size = "Standard_D2s_v3", install_nginx = false
#   ingress_rules = { ssh = local.ssh, http = { port = 80, source = "*" } }

# TODO 5 module "db" (../../modules/shop_vm)
#   role = "db", instance_names = ["db"], install_nginx = false
#   ingress_rules = { ssh = local.ssh, postgresql = { port = 5432, source = <address space ของ VNet> } }
#   คำใบ้: module.network มี output address_space
# Day 3 · ShopLab Backoffice: Terraform สร้างเครื่อง, Ansible ตั้งค่า (หาเครื่องจาก Tag Role ใน RG ของตัวเอง)
locals {
  name = "shop-${var.student_id}-day3"
  ssh  = { port = 22, source = var.admin_cidr }
}
 
data "azurerm_resource_group" "student" {
  name = var.resource_group_name
}
 
module "network" {
  source              = "../../modules/shop_network"
  name                = local.name
  resource_group_name = data.azurerm_resource_group.student.name
  location            = var.location
  address_space       = "10.${var.student_num}.0.0/16"
  tags                = local.tags
}
 
module "web" {
  source = "../../modules/shop_vm"
 
  student_id          = var.student_id
  name_prefix         = local.name
  role                = "web"
  instance_names      = ["web"]
  size                = "Standard_D2s_v3"
  install_nginx       = false # Ansible เป็นคนติดตั้ง
  resource_group_name = data.azurerm_resource_group.student.name
  location            = var.location
  subnet_id           = module.network.subnet_id
  ssh_public_key      = var.ssh_public_key
  tags                = local.tags
  ingress_rules = {
    ssh  = local.ssh
    http = { port = 80, source = "*" }
  }
}
 
module "db" {
  source = "../../modules/shop_vm"
 
  student_id          = var.student_id
  name_prefix         = local.name
  role                = "db"
  instance_names      = ["db"]
  size                = "Standard_D2s_v3"
  install_nginx       = false
  resource_group_name = data.azurerm_resource_group.student.name
  location            = var.location
  subnet_id           = module.network.subnet_id
  ssh_public_key      = var.ssh_public_key
  tags                = local.tags
  ingress_rules = {
    ssh        = local.ssh
    postgresql = { port = 5432, source = module.network.address_space } # เฉพาะใน VNet
  }
}
