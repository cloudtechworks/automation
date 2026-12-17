@minLength(1)
@maxLength(63)
param serverName string

@minLength(1)
param adminGroupName string

@minLength(36)
@maxLength(36)
param adminGroupObjectId string

param authenticationMode 'EntraOnly' | 'Mixed' = 'EntraOnly'

param sqlAdminLogin string = ''

@secure()
param sqlAdminPassword string = ''

param location string = resourceGroup().location
param tags object = {}

var entraOnlyEnabled = authenticationMode == 'EntraOnly'

var verifiedGroupId = adminGroupObjectId == '00000000-0000-0000-0000-000000000000' ? fail('Supply the verified Entra group object ID.') : adminGroupObjectId

resource server 'Microsoft.Sql/servers@2023-08-01' = {
  name: serverName
  location: location
  tags: tags
  properties: {
    version: '12.0'
    minimalTlsVersion: '1.2'
    publicNetworkAccess: 'Disabled'
    administratorLogin: entraOnlyEnabled ? null : (!empty(trim(sqlAdminLogin)) ? sqlAdminLogin : fail('Mixed mode requires a SQL server administrator login.'))
    administratorLoginPassword: entraOnlyEnabled ? null : (!empty(sqlAdminPassword) ? sqlAdminPassword : fail('Mixed mode requires a secure SQL server administrator password.'))
    administrators: entraOnlyEnabled ? {
      administratorType: 'ActiveDirectory'
      principalType: 'Group'
      login: adminGroupName
      sid: verifiedGroupId
      tenantId: tenant().tenantId
      azureADOnlyAuthentication: true
    } : null
  }
}

resource dba 'Microsoft.Sql/servers/administrators@2023-08-01' = {
  parent: server
  name: 'ActiveDirectory'
  properties: {
    administratorType: 'ActiveDirectory'
    login: adminGroupName
    sid: verifiedGroupId
    tenantId: tenant().tenantId
  }
}

resource entraOnly 'Microsoft.Sql/servers/azureADOnlyAuthentications@2023-08-01' = {
  parent: server
  name: 'Default'
  properties: {
    azureADOnlyAuthentication: entraOnlyEnabled
  }
  dependsOn: [dba]
}

output serverId string = server.id
output fqdn string = server.properties.fullyQualifiedDomainName
