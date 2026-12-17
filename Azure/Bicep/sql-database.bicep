import { databaseSku, longTermRetentionType } from './sql-database.resources.bicep'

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

resource logicalServer 'Microsoft.Sql/servers@2023-08-01' existing = {
  name: serverName
}

module databaseResources './sql-database.resources.bicep' = {
  name: 'sql-db-${uniqueString(logicalServer.id, databaseName, deployment().name)}'
  params: {
    serverName: serverName
    databaseName: databaseName
    sku: sku
    backupStorageRedundancy: backupStorageRedundancy
    autoPauseDelay: autoPauseDelay
    longTermRetention: longTermRetention
    maxDataSizeGiB: maxDataSizeGiB
    location: logicalServer.location
    tags: tags
  }
}

output databaseId string = databaseResources.outputs.databaseId
output name string = databaseResources.outputs.name
