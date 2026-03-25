metadata description = 'Creates an Azure App Service with optional system-assigned managed identity.'

@description('The name of the App Service.')
param name string

@description('The location for the App Service.')
param location string = resourceGroup().location

@description('Tags to apply to the App Service.')
param tags object = {}

@description('The resource ID of the App Service Plan.')
param appServicePlanId string

@description('The runtime stack name (e.g., dotnetcore, node, python, java).')
param runtimeName string

@description('The runtime version (e.g., 8.0, 20-lts, 3.11).')
param runtimeVersion string

@description('Application settings as key-value pairs.')
param appSettings object = {}

@description('Whether to enable system-assigned managed identity.')
param managedIdentity bool = true

var runtimeNameAndVersion = '${runtimeName}|${runtimeVersion}'

var formattedAppSettings = [
  for key in objectKeys(appSettings): {
    name: key
    value: appSettings[key]
  }
]

resource appService 'Microsoft.Web/sites@2023-12-01' = {
  name: name
  location: location
  tags: tags
  identity: {
    type: managedIdentity ? 'SystemAssigned' : 'None'
  }
  properties: {
    serverFarmId: appServicePlanId
    httpsOnly: true
    siteConfig: {
      linuxFxVersion: runtimeNameAndVersion
      alwaysOn: true
      ftpsState: 'Disabled'
      minTlsVersion: '1.2'
      appSettings: formattedAppSettings
    }
  }
}

output name string = appService.name
output uri string = 'https://${appService.properties.defaultHostName}'
output identityPrincipalId string = managedIdentity ? appService.identity.principalId : ''
