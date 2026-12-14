resource "azurerm_storage_account" "my_azure_storage_account" {
  name                     = substr(lower(replace(replace("${var.name_prefix}st${var.location}-${var.environments}", "-", "")," ", "")), 0, 24)
  resource_group_name      = azurerm_resource_group.azure-rg.name
  location                 = var.location
  account_tier             = var.storage_account_tier
  account_replication_type = var.storage_replication_type
  account_kind             = "StorageV2"
  min_tls_version          = "TLS1_2"

  public_network_access_enabled   = var.public_network_access_enabled
  allow_nested_items_to_be_public = false

  blob_properties {
    versioning_enabled = true
  }

  tags = var.tags
}

resource "azurerm_storage_container" "my_azure-mobile_media" {
  #storage_account_name = azurerm_storage_account.my_azure_storage_account.name
  name                  = "mobile-media-container"
  storage_account_id    = azurerm_storage_account.my_azure_storage_account.id
  container_access_type = "private"
}

resource "azurerm_storage_container" "my-azure-mobile_assets" {
  #storage_account_name = azurerm_storage_account.my_azure_storage_account.name
  name                  = "mobile-assets-container"
  storage_account_id    = azurerm_storage_account.my_azure_storage_account.id
  container_access_type = "private"
}

resource "azurerm_redis_cache" "mobile_cache" {
  name                = "${var.name_prefix}-${var.location}-${var.environments}-redis"
  location            = var.location
  resource_group_name = azurerm_resource_group.azure-rg.name
  capacity            = var.redis_capacity
  family              = var.redis_family
  sku_name            = var.redis_sku_name

  public_network_access_enabled = var.public_network_access_enabled
  minimum_tls_version           = "1.2"
  non_ssl_port_enabled          = false

  redis_configuration {
    maxmemory_policy = "volatile-lru"
  }

  tags = var.tags
}