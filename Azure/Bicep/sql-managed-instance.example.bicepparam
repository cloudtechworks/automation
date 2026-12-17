using './sql-managed-instance.bicep'

param instanceName = 'mi-replace-example'
param databaseName = 'app'
param subnetId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-example/providers/Microsoft.Network/virtualNetworks/vnet-example/subnets/sql-mi'
param adminGroupName = 'example-sql-admins'
param adminGroupObjectId = '00000000-0000-0000-0000-000000000000'
