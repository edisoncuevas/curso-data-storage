# Pipeline de Infraestructura: Terraform + GitHub Actions

Despliega un **Resource Group** y una **Storage Account** en Azure usando Terraform, con un pipeline de CI/CD en GitHub Actions.

## Estructura

```
├── .github/workflows/terraform.yml   # Pipeline: plan en PR, apply en main
└── terraform/
    ├── versions.tf    # Provider azurerm y backend remoto
    ├── variables.tf   # Variables con validaciones
    ├── main.tf        # Resource group + storage account
    ├── outputs.tf     # Outputs (nombres, IDs, endpoint)
    └── dev.tfvars     # Valores para el ambiente dev
```

## Requisitos previos

### 1. Backend remoto para el estado

El estado de Terraform se guarda en una storage account separada (creada una sola vez, manualmente):

```bash
az group create --name rg-tfstate --location eastus2
az storage account create --name sttfstateXXXX --resource-group rg-tfstate --sku Standard_LRS
az storage container create --name tfstate --account-name sttfstateXXXX
```

### 2. Identidad para GitHub Actions (OIDC, sin contraseñas)

```bash
# Crear App Registration y service principal
az ad app create --display-name "github-terraform-pipeline"
az ad sp create --id <APP_ID>

# Dar permisos sobre la suscripción
az role assignment create --assignee <APP_ID> --role Contributor \
  --scope /subscriptions/<SUBSCRIPTION_ID>

# Federated credential para la rama main
az ad app federated-credential create --id <APP_ID> --parameters '{
  "name": "github-main",
  "issuer": "https://token.actions.githubusercontent.com",
  "subject": "repo:<ORG>/<REPO>:ref:refs/heads/main",
  "audiences": ["api://AzureADTokenExchange"]
}'

# Federated credential para pull requests
az ad app federated-credential create --id <APP_ID> --parameters '{
  "name": "github-pr",
  "issuer": "https://token.actions.githubusercontent.com",
  "subject": "repo:<ORG>/<REPO>:pull_request",
  "audiences": ["api://AzureADTokenExchange"]
}'

# Federated credential para el environment production (job apply)
az ad app federated-credential create --id <APP_ID> --parameters '{
  "name": "github-env-production",
  "issuer": "https://token.actions.githubusercontent.com",
  "subject": "repo:<ORG>/<REPO>:environment:production",
  "audiences": ["api://AzureADTokenExchange"]
}'
```

### 3. Secrets en GitHub

En **Settings → Secrets and variables → Actions** crear:

| Secret | Valor |
|---|---|
| `AZURE_CLIENT_ID` | App ID de la App Registration |
| `AZURE_TENANT_ID` | ID del tenant de Entra ID |
| `AZURE_SUBSCRIPTION_ID` | ID de la suscripción |
| `TFSTATE_RG` | `rg-tfstate` |
| `TFSTATE_SA` | Nombre de la storage account del estado |

### 4. Environment con aprobación (opcional pero recomendado)

En **Settings → Environments** crear `production` y agregar *required reviewers* para que el `apply` requiera aprobación manual.

## Flujo del pipeline

1. **Pull request a `main`** → `fmt -check`, `init`, `validate`, `plan`; el plan se comenta en el PR.
2. **Merge/push a `main`** → se genera el plan, y el job `apply` (con aprobación del environment) lo aplica.

## Uso local

```bash
cd terraform
terraform init \
  -backend-config="resource_group_name=rg-tfstate" \
  -backend-config="storage_account_name=sttfstateXXXX" \
  -backend-config="container_name=tfstate" \
  -backend-config="key=pipeline-demo.tfstate"

terraform plan -var-file=dev.tfvars
terraform apply -var-file=dev.tfvars
```

> **Nota:** el nombre de la storage account (`storage_account_name` en `dev.tfvars`) debe ser único globalmente en Azure. Cámbialo antes de desplegar.
