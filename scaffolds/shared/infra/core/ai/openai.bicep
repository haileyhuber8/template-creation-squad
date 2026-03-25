metadata description = 'Creates an Azure OpenAI account with a model deployment.'

@description('The name of the Azure OpenAI account.')
param name string

@description('The location for the Azure OpenAI account.')
param location string = resourceGroup().location

@description('Tags to apply to the Azure OpenAI account.')
param tags object = {}

@description('The model name to deploy.')
param modelName string = 'gpt-4o'

@description('The model version to deploy.')
param modelVersion string

@description('The SKU name for the Azure OpenAI account.')
param skuName string = 'S0'

@description('The capacity for the model deployment in thousands of tokens per minute.')
param deploymentCapacity int = 30

@description('Whether to disable local (key-based) authentication.')
param disableLocalAuth bool = true

resource openAi 'Microsoft.CognitiveServices/accounts@2024-04-01-preview' = {
  name: name
  location: location
  tags: tags
  kind: 'OpenAI'
  sku: {
    name: skuName
  }
  properties: {
    customSubDomainName: name
    disableLocalAuth: disableLocalAuth
    publicNetworkAccess: 'Enabled'
  }
}

resource deployment 'Microsoft.CognitiveServices/accounts/deployments@2024-04-01-preview' = {
  parent: openAi
  name: modelName
  sku: {
    name: 'Standard'
    capacity: deploymentCapacity
  }
  properties: {
    model: {
      format: 'OpenAI'
      name: modelName
      version: modelVersion
    }
  }
}

output name string = openAi.name
output endpoint string = openAi.properties.endpoint
output id string = openAi.id
