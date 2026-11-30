targetScope = 'subscription'

import { resourceName } from '../../modules/naming.bicep'

param location string = deployment().location
param environment string
param regionCode string
@description('Spoke workload name -> subscription ID, passed by the workflow.')
param spokeSubscriptionIds object

var workloads = loadJsonContent('workloads.json').workloads
var hubDomain = workloads.connectivity.domain
var hubRgName = resourceName('rg', hubDomain, 'hub', environment, regionCode, 1)
var hubVnetName = resourceName('vnet', hubDomain, 'hub', environment, regionCode, 1)
var spokes = filter(items(workloads), w => w.value.network.role == 'spoke')

// Names must match network-stack.bicep, which names spoke RGs and VNets with purpose 'net'.
var spokeTargets = [for s in spokes: {
  domain: s.value.domain
  subscriptionId: spokeSubscriptionIds[s.key]
  rgName: resourceName('rg', s.value.domain, 'net', environment, regionCode, 1)
  vnetName: resourceName('vnet', s.value.domain, 'net', environment, regionCode, 1)
}]

module hub '../../modules/networking/network-stack.bicep' = {
  name: 'deploy-connectivity-network'
  params: {
    workloads: workloads
    workload: 'connectivity'
    purpose: 'hub'
    environment: environment
    regionCode: regionCode
    location: location
  }
}

// One peering at a time on the hub VNet (parallel writes can fail with AnotherOperationInProgress).
@batchSize(1)
module hubToSpoke '../../modules/networking/peering.bicep' = [for t in spokeTargets: {
  name: 'deploy-peer-${hubDomain}-to-${t.domain}'
  scope: resourceGroup(hubRgName)
  dependsOn: [hub]
  params: {
    vnetName: hubVnetName
    peeringName: 'peer-${hubDomain}-to-${t.domain}'
    remoteVnetId: resourceId(t.subscriptionId, t.rgName, 'Microsoft.Network/virtualNetworks', t.vnetName)
  }
}]

module spokeToHub '../../modules/networking/peering.bicep' = [for t in spokeTargets: {
  name: 'deploy-peer-${t.domain}-to-${hubDomain}'
  scope: resourceGroup(t.subscriptionId, t.rgName)
  dependsOn: [hub]
  params: {
    vnetName: t.vnetName
    peeringName: 'peer-${t.domain}-to-${hubDomain}'
    remoteVnetId: resourceId(hubRgName, 'Microsoft.Network/virtualNetworks', hubVnetName)
  }
}]

output connectivityResourceGroupName string = hub.outputs.resourceGroupName
