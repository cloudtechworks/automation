using './sql-database.bicep'

param serverName = 'sql-replace-example'
param databaseName = 'app'
param sku = 'GP_S_Gen5_2'
param autoPauseDelay = 60
