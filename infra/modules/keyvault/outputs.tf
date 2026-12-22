output "id" {
  description = "ID of keyvault"
  value       = azurerm_key_vault.this.id
}

output "vault_uri" {
  description = "uri of keyvault"
  value       = azurerm_key_vault.this.vault_uri

}

output "name" {
  description = "Name of the KeyVault"
  value       = azurerm_key_vault.this.name
}