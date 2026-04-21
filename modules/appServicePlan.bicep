@description('Name of the App Service Plan.')
param name string

@description('Azure region for the App Service Plan.')
param location string

@description('SKU name for the plan.')
param skuName string = 'B1'

@description('Resource tags.')
param tags object = {}

resource appServicePlan 'Microsoft.Web/serverfarms@2023-12-01' = {
  name: name
  location: location
  tags: tags
  sku: {
    name: skuName
  }
  properties: {
    reserved: false
  }
}

output id string = appServicePlan.id
output name string = appServicePlan.name
