// ---------------------------------------------------------------------------
// Azure Traffic Manager + Web Apps Failover Demo
// Deploys two Web Apps behind a Traffic Manager profile with priority routing.
// ---------------------------------------------------------------------------

targetScope = 'resourceGroup'

@description('Primary Azure region.')
param primaryLocation string = 'westus2'

@description('Secondary Azure region.')
param secondaryLocation string = 'centralus'

@description('App name suffix for globally unique names.')
param appNameSuffix string = uniqueString(resourceGroup().id)

@description('App Service Plan SKU.')
param planSku string = 'B1'

@description('Resource tags applied to all resources.')
param tags object = {
  environment: 'demo'
  project: 'traffic-manager-failover'
}

// ---------------------------------------------------------------------------
// Naming
// ---------------------------------------------------------------------------
var primaryPlanName   = 'plan-primary-${appNameSuffix}'
var secondaryPlanName = 'plan-secondary-${appNameSuffix}'
var primaryAppName    = 'app-primary-${appNameSuffix}'
var secondaryAppName  = 'app-secondary-${appNameSuffix}'
var tmProfileName     = 'tm-failover-${appNameSuffix}'

// ---------------------------------------------------------------------------
// App Service Plans
// ---------------------------------------------------------------------------
module primaryPlan 'modules/appServicePlan.bicep' = {
  name: 'deploy-primary-plan'
  params: {
    name: primaryPlanName
    location: primaryLocation
    skuName: planSku
    tags: tags
  }
}

module secondaryPlan 'modules/appServicePlan.bicep' = {
  name: 'deploy-secondary-plan'
  params: {
    name: secondaryPlanName
    location: secondaryLocation
    skuName: planSku
    tags: tags
  }
}

// ---------------------------------------------------------------------------
// Web Apps
// ---------------------------------------------------------------------------
module primaryApp 'modules/webApp.bicep' = {
  name: 'deploy-primary-app'
  params: {
    name: primaryAppName
    location: primaryLocation
    appServicePlanId: primaryPlan.outputs.id
    tags: tags
  }
}

module secondaryApp 'modules/webApp.bicep' = {
  name: 'deploy-secondary-app'
  params: {
    name: secondaryAppName
    location: secondaryLocation
    appServicePlanId: secondaryPlan.outputs.id
    tags: tags
  }
}

// ---------------------------------------------------------------------------
// Traffic Manager
// ---------------------------------------------------------------------------
module trafficManager 'modules/trafficManager.bicep' = {
  name: 'deploy-traffic-manager'
  params: {
    name: tmProfileName
    dnsRelativeName: tmProfileName
    primaryEndpointResourceId: primaryApp.outputs.id
    secondaryEndpointResourceId: secondaryApp.outputs.id
    tags: tags
  }
}

// ---------------------------------------------------------------------------
// Outputs
// ---------------------------------------------------------------------------
output trafficManagerFqdn string  = trafficManager.outputs.fqdn
output trafficManagerUrl string   = 'https://${trafficManager.outputs.fqdn}'
output primaryAppUrl string       = 'https://${primaryApp.outputs.defaultHostName}'
output secondaryAppUrl string     = 'https://${secondaryApp.outputs.defaultHostName}'
