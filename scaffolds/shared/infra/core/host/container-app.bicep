metadata description = 'Creates an Azure Container App with user-assigned managed identity.'

@description('The name of the Container App.')
param name string

@description('The location for the Container App.')
param location string = resourceGroup().location

@description('Tags to apply to the Container App.')
param tags object = {}

@description('The resource ID of the Container Apps Environment.')
param containerAppsEnvironmentId string

@description('The container image name (e.g., mcr.microsoft.com/hello-world:latest).')
param imageName string

@description('The target port the container listens on.')
param targetPort int

@description('Environment variables for the container.')
param env array = []

@description('The resource ID of the user-assigned managed identity.')
param identityId string = ''

@description('The container registry server (e.g., myregistry.azurecr.io).')
param registryServer string = ''

var hasIdentity = !empty(identityId)

resource containerApp 'Microsoft.App/containerApps@2024-03-01' = {
  name: name
  location: location
  tags: tags
  identity: hasIdentity
    ? {
        type: 'UserAssigned'
        userAssignedIdentities: {
          '${identityId}': {}
        }
      }
    : { type: 'None' }
  properties: {
    managedEnvironmentId: containerAppsEnvironmentId
    configuration: {
      activeRevisionsMode: 'Single'
      ingress: {
        external: true
        targetPort: targetPort
        transport: 'auto'
      }
      registries: !empty(registryServer) && hasIdentity
        ? [
            {
              server: registryServer
              identity: identityId
            }
          ]
        : []
    }
    template: {
      containers: [
        {
          name: name
          image: imageName
          env: env
          resources: {
            cpu: json('0.5')
            memory: '1Gi'
          }
        }
      ]
      scale: {
        minReplicas: 0
        maxReplicas: 10
      }
    }
  }
}

output name string = containerApp.name
output uri string = 'https://${containerApp.properties.configuration.ingress.fqdn}'
output identityPrincipalId string = hasIdentity
  ? containerApp.identity.userAssignedIdentities[identityId].principalId
  : ''
