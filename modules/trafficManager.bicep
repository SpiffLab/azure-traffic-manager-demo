@description('Name of the Traffic Manager profile.')
param name string

@description('DNS-relative name for the Traffic Manager profile (must be globally unique).')
param dnsRelativeName string

@description('DNS TTL in seconds.')
param ttl int = 30

@description('Health probe path.')
param probePath string = '/'

@description('Health probe protocol.')
@allowed(['HTTP', 'HTTPS', 'TCP'])
param probeProtocol string = 'HTTPS'

@description('Health probe port.')
param probePort int = 443

@description('Health probe interval in seconds.')
param probeInterval int = 10

@description('Number of consecutive probe failures before endpoint is marked degraded.')
param probeTimeout int = 3

@description('Resource tags.')
param tags object = {}

@description('Primary endpoint target resource ID.')
param primaryEndpointResourceId string

@description('Secondary endpoint target resource ID.')
param secondaryEndpointResourceId string

@description('Primary endpoint name.')
param primaryEndpointName string = 'primary-westus2'

@description('Secondary endpoint name.')
param secondaryEndpointName string = 'secondary-centralus'

resource trafficManagerProfile 'Microsoft.Network/trafficmanagerprofiles@2022-04-01' = {
  name: name
  location: 'global'
  tags: tags
  properties: {
    profileStatus: 'Enabled'
    trafficRoutingMethod: 'Priority'
    dnsConfig: {
      relativeName: dnsRelativeName
      ttl: ttl
    }
    monitorConfig: {
      protocol: probeProtocol
      port: probePort
      path: probePath
      intervalInSeconds: probeInterval
      toleratedNumberOfFailures: probeTimeout
      timeoutInSeconds: 5
    }
    endpoints: [
      {
        name: primaryEndpointName
        type: 'Microsoft.Network/trafficManagerProfiles/azureEndpoints'
        properties: {
          targetResourceId: primaryEndpointResourceId
          endpointStatus: 'Enabled'
          priority: 1
        }
      }
      {
        name: secondaryEndpointName
        type: 'Microsoft.Network/trafficManagerProfiles/azureEndpoints'
        properties: {
          targetResourceId: secondaryEndpointResourceId
          endpointStatus: 'Enabled'
          priority: 2
        }
      }
    ]
  }
}

output fqdn string = trafficManagerProfile.properties.dnsConfig.fqdn
output id string = trafficManagerProfile.id
output name string = trafficManagerProfile.name
