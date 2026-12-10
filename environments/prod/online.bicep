targetScope = 'subscription'

import { resourceName } from '../../modules/naming.bicep'
import { resolveTags } from '../../modules/resource-groups/tags.bicep'

param location string = deployment().location
param environment string
param regionCode string

var workloads = loadJsonContent('workloads.json').workloads
var tags = resolveTags(workloads, 'online', environment)
var domain = workloads.online.domain
var appRgName = resourceName('rg', domain, 'app', environment, regionCode, 1)

module spoke '../../modules/networking/network-stack.bicep' = {
  name: 'deploy-online-network'
  params: {
    workloads: workloads
    workload: 'online'
    purpose: 'net'
    environment: environment
    regionCode: regionCode
    location: location
  }
}

module appRg '../../modules/resource-groups/resourceGroup.bicep' = {
  name: 'deploy-online-app-rg'
  params: {
    resourceGroupName: appRgName
    location: location
    tags: tags
  }
}

module web '../../modules/compute/app-service.bicep' = {
  name: 'deploy-online-web'
  scope: resourceGroup(appRgName)
  dependsOn: [appRg]
  params: {
    planName: resourceName('asp', domain, 'web', environment, regionCode, 1)
    appName: '${resourceName('app', domain, 'web', environment, regionCode, 1)}-${uniqueString(subscription().id)}'
    location: location
    tags: tags
  }
}
