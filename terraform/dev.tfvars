resource_group_name      = "rg-pipeline-dev"
location                 = "eastus2"
storage_account_name     = "stpipelinedev001" # debe ser único globalmente: cámbialo
storage_account_tier     = "Standard"
storage_replication_type = "LRS"
environment              = "dev"

tags = {
  project = "pipeline-demo"
  owner   = "edisoncuevas"
}
