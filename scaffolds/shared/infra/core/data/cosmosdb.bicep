metadata description = 'Creates an Azure Cosmos DB account with a NoSQL database and containers.'

@description('The name of the Cosmos DB account.')
param name string

@description('The location for the Cosmos DB account.')
param location string = resourceGroup().location

@description('Tags to apply to the Cosmos DB account.')
param tags object = {}

@description('The name of the database to create.')
param databaseName string

@description('The containers to create. Each entry must have a name and partitionKeyPath.')
param containers array = []

resource cosmosDb 'Microsoft.DocumentDB/databaseAccounts@2024-02-15-preview' = {
  name: name
  location: location
  tags: tags
  kind: 'GlobalDocumentDB'
  properties: {
    databaseAccountOfferType: 'Standard'
    consistencyPolicy: {
      defaultConsistencyLevel: 'Session'
    }
    locations: [
      {
        locationName: location
        failoverPriority: 0
        isZoneRedundant: false
      }
    ]
    disableLocalAuth: true
    publicNetworkAccess: 'Enabled'
  }
}

resource database 'Microsoft.DocumentDB/databaseAccounts/sqlDatabases@2024-02-15-preview' = {
  parent: cosmosDb
  name: databaseName
  properties: {
    resource: {
      id: databaseName
    }
  }
}

resource container 'Microsoft.DocumentDB/databaseAccounts/sqlDatabases/containers@2024-02-15-preview' = [
  for c in containers: {
    parent: database
    name: c.name
    properties: {
      resource: {
        id: c.name
        partitionKey: {
          paths: [c.partitionKeyPath]
          kind: 'Hash'
        }
      }
    }
  }
]

output name string = cosmosDb.name
output endpoint string = cosmosDb.properties.documentEndpoint
output id string = cosmosDb.id
output databaseName string = database.name
