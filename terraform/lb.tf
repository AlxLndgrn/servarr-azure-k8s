resource "azurerm_public_ip" "lb" {
  name                = "lb-pub-ip"
  location            = azurerm_resource_group.cluster.location
  resource_group_name = azurerm_resource_group.cluster.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_lb" "lb" {
  name                = "cluster-lb"
  location            = azurerm_resource_group.cluster.location
  resource_group_name = azurerm_resource_group.cluster.name

  frontend_ip_configuration {
    name                 = "pub-ip"
    public_ip_address_id = azurerm_public_ip.lb.id
  }
}

resource "azurerm_lb_backend_address_pool" "cluster" {
  loadbalancer_id = azurerm_lb.lb.id
  name            = "BackEndAddressPool"
}

resource "azurerm_network_interface_backend_address_pool_association" "cluster" {
  network_interface_id    = azurerm_network_interface.cluster_worker.id
  ip_configuration_name   = "internal"
  backend_address_pool_id = azurerm_lb_backend_address_pool.cluster.id
}

resource "azurerm_lb_rule" "cluster_http" {
  loadbalancer_id                = azurerm_lb.lb.id
  name                           = "HttpIngress"
  protocol                       = "Tcp"
  frontend_port                  = 80
  backend_port                   = 30080
  frontend_ip_configuration_name = "pub-ip"
  disable_outbound_snat          = true
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.cluster.id]
  probe_id                       = azurerm_lb_probe.cluster_http.id
}

resource "azurerm_lb_probe" "cluster_http" {
  loadbalancer_id = azurerm_lb.lb.id
  name            = "HttpProbe"
  port            = 30080
}

# resource "azurerm_lb_rule" "cluster_https" {
#   loadbalancer_id                = azurerm_lb.lb.id
#   name                           = "IngressControllerHttpsEntrypoint"
#   protocol                       = "Tcp"
#   frontend_port                  = 443
#   backend_port                   = 30443
#   backend_address_pool_ids       = [azurerm_lb_backend_address_pool.cluster.id]
#   frontend_ip_configuration_name = "pub-ip"
# }
