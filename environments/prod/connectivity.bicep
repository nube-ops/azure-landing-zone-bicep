targetScope = 'subscription'

param location string = deployment().location
param environment string
param regionCode string

module hub '../../modules/networking/network-stack.bicep' = {
  name: 'deploy-connectivity-network'
  params: {
    workloads: loadJsonContent('workloads.json').workloads
    workload: 'connectivity'
    purpose: 'hub'
    environment: environment
    regionCode: regionCode
    location: location
  }
}

output connectivityResourceGroupName string = hub.outputs.resourceGroupName
