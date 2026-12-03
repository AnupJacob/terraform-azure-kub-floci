resource "azurerm_resource_group" "azure-rg" {
  name     = "${local.name_prefix}-rg"
  location = var.location
}

resource "azurerm_virtual_network" "azure-virtual-network" {
  name                = "${local.name_prefix}-vnet"
  location            = azurerm_resource_group.azure-rg.location
  resource_group_name = azurerm_resource_group.azure-rg.name
  address_space       = [var.vnet_cidr]
}

resource "azurerm_subnet" "aks-subnet" {
  name                 = "${local.name_prefix}-aks-subnet"
  resource_group_name  = azurerm_resource_group.azure-rg.name
  virtual_network_name = azurerm_virtual_network.azure-virtual-network.name
  address_prefixes     = [var.aks_subnet_cidr]
}

resource "azurerm_subnet" "riya-app-subnet" {
  name                 = "${local.name_prefix}-riya-app-subnet"
  resource_group_name  = azurerm_resource_group.azure-rg.name
  virtual_network_name = azurerm_virtual_network.azure-virtual-network.name
  address_prefixes     = [var.app_subnet_cidr]
}

resource "azurerm_network_security_group" "aks-security-group" {
  name                = "${local.name_prefix}-aks-nsg"
  location            = azurerm_resource_group.azure-rg.location
  resource_group_name = azurerm_resource_group.azure-rg.name

  security_rule {
    name                       = "AllowHTTPSInbound"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

resource "azurerm_subnet_network_security_group_association" "aks-sg-association" {
  subnet_id                 = azurerm_subnet.aks-subnet.id
  network_security_group_id = azurerm_network_security_group.aks-security-group.id
}

resource "azurerm_user_assigned_identity" "aks-user-identity" {
  name                = "${local.name_prefix}-aks-identity"
  location            = azurerm_resource_group.azure-rg.location
  resource_group_name = azurerm_resource_group.azure-rg.name
}

resource "azurerm_role_assignment" "aks_network_contributor" {
  scope                = azurerm_virtual_network.azure-virtual-network.id
  role_definition_name = "Network Contributor"
  principal_id         = azurerm_user_assigned_identity.aks-user-identity.principal_id
}

resource "azurerm_kubernetes_cluster" "azure-kube-cluster-main" {
  name                = "${local.name_prefix}-aks"
  location            = azurerm_resource_group.azure-rg.location
  resource_group_name = azurerm_resource_group.azure-rg.name
  dns_prefix          = "${local.name_prefix}-dns"
  kubernetes_version  = var.kubernetes_version

  default_node_pool {
    name           = "default"
    node_count     = var.aks_node_count
    vm_size        = var.aks_vm_size
    vnet_subnet_id = azurerm_subnet.aks-subnet.id
  }

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.aks-user-identity.id]
  }

  network_profile {
    network_plugin = "azure"
    service_cidr   = "10.240.0.0/16"
    dns_service_ip = "10.240.0.10"
  }

  node_provisioning_profile {
    mode = "Manual"
  }
  depends_on = [
    azurerm_role_assignment.aks_network_contributor
  ]
}

data "azurerm_client_config" "azure_client_config" {}

resource "azurerm_user_assigned_identity" "api_workload" {
  name                = "${var.name_prefix}-api-user-assigned-identity"
  location            = var.location
  resource_group_name = azurerm_resource_group.azure-rg.name
  tags                = var.tags
}

resource "azurerm_key_vault" "key_vault" {
  name                          = "${var.name_prefix}-kv-${var.environments}-${substr(lower(replace(var.location, " ", "")), 0, 3)}"
  location                      = azurerm_resource_group.azure-rg.location
  resource_group_name           = azurerm_resource_group.azure-rg.name
  tenant_id                     = data.azurerm_client_config.azure_client_config.tenant_id
  sku_name                      = "standard"
  rbac_authorization_enabled    = true
  soft_delete_retention_days    = 7
  purge_protection_enabled      = var.purge_protection_enabled
  public_network_access_enabled = var.public_network_access_enabled
  tags                          = var.tags
}

resource "azurerm_private_dns_zone" "private-dns-zone" {
  name                = "privatelink.vaultcore.azure.net"
  resource_group_name = azurerm_resource_group.azure-rg.name
  tags                = var.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "private-dns-zone-virtual-network-link" {
  name = "${var.name_prefix}-keyvault-private-dns-link"
  #  resource_group_name   = azurerm_resource_group.azure-rg.name
  private_dns_zone_id  = azurerm_private_dns_zone.private-dns-zone.id
  virtual_network_id   = azurerm_virtual_network.azure-virtual-network.id
  registration_enabled = false
  tags                 = var.tags
}

resource "azurerm_private_endpoint" "private-endpoint" {
  name                = "${var.name_prefix}-keyvault-private-endpoint"
  location            = var.location
  resource_group_name = azurerm_resource_group.azure-rg.name
  subnet_id           = azurerm_subnet.riya-app-subnet.id
  tags                = var.tags

  private_service_connection {
    name                           = "${var.name_prefix}-keyvault-private-service-connection"
    private_connection_resource_id = azurerm_key_vault.key_vault.id
    is_manual_connection           = false
    subresource_names              = ["vault"]
  }

  private_dns_zone_group {
    name                 = "default"
    private_dns_zone_ids = [azurerm_private_dns_zone.private-dns-zone.id]
  }
}

resource "azurerm_private_dns_zone" "private-dns-zone-postgresql" {
  count               = var.postgresql_server_id != null ? 1 : 0
  name                = "privatelink.postgres.database.azure.com"
  resource_group_name = azurerm_resource_group.azure-rg.name
  tags                = var.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "postgresql" {
  count = var.postgresql_server_id != null ? 1 : 0
  name  = "${var.name_prefix}-postgresql-dns-link"
  #  resource_group_name   = azurerm_resource_group.azure-rg.name
  private_dns_zone_id  = azurerm_private_dns_zone.private-dns-zone-postgresql[0].id
  virtual_network_id   = azurerm_virtual_network.azure-virtual-network.id
  registration_enabled = false
  tags                 = var.tags
}

resource "azurerm_private_endpoint" "postgresql-private-endpoint" {
  count               = var.postgresql_server_id != null ? 1 : 0
  name                = "${var.name_prefix}-postgresql-private-endpoint"
  location            = var.location
  resource_group_name = azurerm_resource_group.azure-rg.name
  subnet_id           = azurerm_subnet.riya-app-subnet.id
  tags                = var.tags

  private_service_connection {
    name                           = "${var.name_prefix}-postgresql-private-service-connection"
    private_connection_resource_id = var.postgresql_server_id
    is_manual_connection           = false
    subresource_names              = ["postgresqlServer"]
  }

  private_dns_zone_group {
    name                 = "default"
    private_dns_zone_ids = [azurerm_private_dns_zone.private-dns-zone-postgresql[0].id]
  }
}

