# Estado remoto en la Storage Account de infra-platform (contenedor rubenaroca-infra).
# storage_account_name, container_name y key llegan desde backend.hcl:
#   terraform init "-backend-config=backend.hcl"   (con comillas en PowerShell)
#
# Autenticación solo con Entra ID: en local, tu sesión de `az login`; en GitHub
# Actions, OIDC con la identidad de plan o de apply según el job.
terraform {
  backend "azurerm" {
    use_azuread_auth = true
  }
}
