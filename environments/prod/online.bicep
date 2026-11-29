targetScope = 'subscription'

param location string = deployment().location
param environment string
param regionCode string

module spoke '../../modules/networking/network-stack.bicep' = {
  name: 'deploy-online-network'
  params: {
    workloads: loadJsonContent('workloads.json').workloads
    workload: 'online'
    purpose: 'net'
    environment: environment
    regionCode: regionCode
    location: location
  }
}
