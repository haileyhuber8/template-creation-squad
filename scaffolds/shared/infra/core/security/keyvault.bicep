metadata description = 'Creates an Azure Key Vault with RBAC authorization.'

@description('The name of the Key Vault.')
param name string

@description('The location for the Key Vault.')
param location string = resourceGroup().location

@description('Tags to apply to the Key Vault.')
param tags object = {}

@description('The principal ID to assign the Key Vault Administrator role.')
param principalId string = ''

@description('Whether to enable RBAC authorization.')
param enableRbacAuthorization bool = true

@description('Whether to allow public network access.')
param publicNetworkAccess string = 'Enabled'

resource keyVault 'Microsoft.KeyVault/vaults@2023-07-01' = {
  name: name
  location: location
  tags: tags
  properties: {
    tenantId: subscription().tenantId
    sku: {
      family: 'A'
      name: 'standard'
    }
    enableRbacAuthorization: enableRbacAuthorization
    enableSoftDelete: true
    softDeleteRetentionInDays: 7
    publicNetworkAccess: publicNetworkAccess
  }
}

// Assign Key Vault Administrator role to the specified principal
module adminRoleAssignment 'role.bicep' = if (!empty(principalId)) {
  name: '${name}-admin-role'
  params: {
    principalId: principalId
    principalType: 'User'
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', '00482a5a-887f-4fb3-b363-3b7fe8e74483')
  }
}

output name string = keyVault.name
output endpoint string = keyVault.properties.vaultUri
output id string = keyVault.id
