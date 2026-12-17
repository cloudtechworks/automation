@export()
@sealed()
type longTermRetentionType = {
  weeklyRetention: string?
  monthlyRetention: string?
  yearlyRetention: string?
  @minValue(1)
  @maxValue(52)
  weekOfYear: int?
}

@export()
type databaseSku = 'P1' | 'GP_Gen5_2' | 'GP_S_Gen5_1' | 'GP_S_Gen5_2' | 'BC_Gen5_2'

param location string

@minLength(1)
param serverName string

@minLength(1)
@maxLength(128)
param databaseName string

param sku databaseSku

param backupStorageRedundancy 'Local' | 'Zone' | 'Geo' | 'GeoZone' = 'Zone'

param autoPauseDelay int = -1

param longTermRetention longTermRetentionType?

@minValue(1)
@maxValue(1024)
param maxDataSizeGiB int = 32

param tags object = {}

var skus = {
  P1: {
    name: 'Premium'
    tier: 'Premium'
    capacity: 125
  }
  GP_Gen5_2: {
    name: 'GP_Gen5'
    tier: 'GeneralPurpose'
    family: 'Gen5'
    capacity: 2
  }
  GP_S_Gen5_1: {
    name: 'GP_S_Gen5'
    tier: 'GeneralPurpose'
    family: 'Gen5'
    capacity: 1
  }
  GP_S_Gen5_2: {
    name: 'GP_S_Gen5'
    tier: 'GeneralPurpose'
    family: 'Gen5'
    capacity: 2
  }
  BC_Gen5_2: {
    name: 'BC_Gen5'
    tier: 'BusinessCritical'
    family: 'Gen5'
    capacity: 2
  }
}

var effectiveMaxDataSizeGiB = sku == 'P1'
  ? 500
  : sku == 'GP_S_Gen5_1' && maxDataSizeGiB > 512
      ? fail('GP_S_Gen5_1 supports at most 512 GiB of data.')
      : maxDataSizeGiB
var isServerless = startsWith(sku, 'GP_S_')
var yearlyRetention = longTermRetention.?yearlyRetention ?? 'PT0S'
var ltrIsEnabled = (longTermRetention.?weeklyRetention ?? 'PT0S') != 'PT0S' || (longTermRetention.?monthlyRetention ?? 'PT0S') != 'PT0S' || yearlyRetention != 'PT0S'
var serverlessAutoPause = autoPauseDelay == -1
  ? -1
  : ltrIsEnabled
      ? fail('Set autoPauseDelay to -1 when configuring long-term retention on a serverless database.')
      : autoPauseDelay >= 15 && autoPauseDelay <= 10080
          ? autoPauseDelay
          : fail('Serverless autoPauseDelay must be -1 or between 15 and 10080 minutes.')

resource logicalServer 'Microsoft.Sql/servers@2023-08-01' existing = {
  name: serverName
}

resource database 'Microsoft.Sql/servers/databases@2023-08-01' = {
  parent: logicalServer
  name: databaseName
  location: location
  tags: tags
  sku: skus[sku]
  properties: {
    zoneRedundant: true
    maxSizeBytes: effectiveMaxDataSizeGiB * 1073741824
    requestedBackupStorageRedundancy: backupStorageRedundancy
    ...(isServerless ? {
      autoPauseDelay: serverlessAutoPause
      minCapacity: json('0.5')
    } : {})
  }
}

resource pitr 'Microsoft.Sql/servers/databases/backupShortTermRetentionPolicies@2023-08-01' = {
  parent: database
  name: 'default'
  properties: {
    retentionDays: 35
  }
}

resource ltr 'Microsoft.Sql/servers/databases/backupLongTermRetentionPolicies@2023-08-01' = if (longTermRetention != null) {
  parent: database
  name: 'default'
  properties: {
    weeklyRetention: longTermRetention.?weeklyRetention ?? 'PT0S'
    monthlyRetention: longTermRetention.?monthlyRetention ?? 'PT0S'
    yearlyRetention: yearlyRetention
    weekOfYear: yearlyRetention == 'PT0S' ? null : (longTermRetention.?weekOfYear ?? fail('Set longTermRetention.weekOfYear when enabling yearly retention.'))
  }
}

output databaseId string = database.id
output name string = database.name
