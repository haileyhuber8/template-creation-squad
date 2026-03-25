metadata description = 'Creates an Application Insights instance with an optional Log Analytics workspace.'

@description('The name of the Application Insights instance.')
param name string

@description('The location for the resources.')
param location string = resourceGroup().location

@description('Tags to apply to the resources.')
param tags object = {}

@description('The resource ID of an existing Log Analytics workspace. If empty, a new workspace is created.')
param logAnalyticsWorkspaceId string = ''

var createWorkspace = empty(logAnalyticsWorkspaceId)

resource logAnalyticsWorkspace 'Microsoft.OperationalInsights/workspaces@2023-09-01' = if (createWorkspace) {
  name: '${name}-law'
  location: location
  tags: tags
  properties: {
    sku: {
      name: 'PerGB2018'
    }
    retentionInDays: 30
  }
}

var workspaceId = createWorkspace ? logAnalyticsWorkspace.id : logAnalyticsWorkspaceId

resource appInsights 'Microsoft.Insights/components@2020-02-02' = {
  name: name
  location: location
  tags: tags
  kind: 'web'
  properties: {
    Application_Type: 'web'
    WorkspaceResourceId: workspaceId
  }
}

output connectionString string = appInsights.properties.ConnectionString
output instrumentationKey string = appInsights.properties.InstrumentationKey
output name string = appInsights.name
output logAnalyticsWorkspaceId string = workspaceId
