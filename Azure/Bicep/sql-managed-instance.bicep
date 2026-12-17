@minLength(1)
@maxLength(63)
param instanceName string
param databaseName string
param location string = resourceGroup().location
@description('Resource ID of an existing subnet delegated to Microsoft.Sql/managedInstances.')
param subnetId string
param adminGroupName string
@minLength(36)
@maxLength(36)
param adminGroupObjectId string
param tags object = {}

resource instance 'Microsoft.Sql/managedInstances@2023-08-01' = {
  name: instanceName
  location: location
  tags: tags
  sku: {
    name: 'GP_Gen5'
    tier: 'GeneralPurpose'
    family: 'Gen5'
    capacity: 4
  }
  identity: {
    type: 'SystemAssigned'
  }
  properties: {
    subnetId: subnetId
    vCores: 4
    storageSizeInGB: 32
    licenseType: 'LicenseIncluded'
    publicDataEndpointEnabled: false
    minimalTlsVersion: '1.2'
    administrators: {
      administratorType: 'ActiveDirectory'
      principalType: 'Group'
      login: adminGroupName
      sid: adminGroupObjectId == '00000000-0000-0000-0000-000000000000' ? fail('Supply an Entra group object ID.') : adminGroupObjectId
      tenantId: tenant().tenantId
      azureADOnlyAuthentication: true
    }
  }
}

resource database 'Microsoft.Sql/managedInstances/databases@2023-08-01' = {
  parent: instance
  name: databaseName
  location: location
  tags: tags
  properties: {}
}

output instanceId string = instance.id
output databaseId string = database.id
output fqdn string = instance.properties.fullyQualifiedDomainName
