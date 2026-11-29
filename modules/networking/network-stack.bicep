targetScope = 'subscription'

import { resourceName } from '../naming.bicep'
import { resolveTags } from '../resource-groups/tags.bicep'

param workloads object
param workload string
@description('hub | net')
param purpose string
param environment string
param regionCode string
param location string

var domain = workloads[workload].domain
var tags = resolveTags(workloads, workload, environment)
var rgName = resourceName('rg', domain, purpose, environment, regionCode, 1)

module rg '../resource-groups/resourceGroup.bicep' = {
  name: 'deploy-${workload}-rg'
  params: { resourceGroupName: rgName, location: location, tags: tags }
}

module vnet 'vnet.bicep' = {
  name: 'deploy-${workload}-vnet'
  scope: resourceGroup(rgName)
  dependsOn: [rg]
  params: {
    name: resourceName('vnet', domain, purpose, environment, regionCode, 1)
    location: location
    tags: tags
    addressPrefixes: [workloads[workload].network.addressPrefix]
    subnets: workloads[workload].network.?subnets ?? []
  }
}

output resourceGroupName string = rg.outputs.name
