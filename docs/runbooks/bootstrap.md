# Puesta en marcha de rubenaroca-infra

Orden de los pasos. Cada uno depende del anterior. Todo en PowerShell 7, repos en `C:\Github`.

## 1. Datos de Cloudflare

En el panel, abre rubenaroca.com > Resumen. En la columna derecha (API) copia el **ID de zona** y el **ID de cuenta**. Los usarás en el paso 6.

## 2. Limpiar los registros heredados

El correo de LucusHost ya no existe, así que se borra todo menos los NS. En DNS > Registros, selecciona y borra todos los A, CNAME, MX, SRV y TXT (los 12 A, `www`, el MX, los 5 SRV y los TXT: SPF, DKIM, DMARC, `_acme-challenge`, `_cpanel-dcv-test-record`, `_caldav*` y `_carddav*`). Email Routing necesita el apex libre de MX y SPF antiguos para poder crear los suyos.

## 3. Tokens de Cloudflare

Mi perfil > Tokens de API > Crear token > Crear token personalizado. Haz dos, limitados a la zona rubenaroca.com (Recursos de zona: Incluir > Zona específica). Los nombres de los permisos pueden aparecer traducidos en tu panel:

| Token | Nombre | Permisos | Se guarda como |
| --- | --- | --- | --- |
| Lectura | `terraform-plan-rubenaroca` | Zone > Zone > Read; Zone > Zone Settings > Read; Zone > DNS > Read | secret del repo |
| Escritura | `terraform-apply-rubenaroca` | Zone > Zone > Edit; Zone > Zone Settings > Edit; Zone > DNS > Edit | secret del environment `prod` |

Si DNSSEC o Email Routing dan 403 en el apply, añade al token de escritura el permiso que indique el error (en su sección de Zona) y vuelve a lanzar el apply.

## 4. Repo en GitHub

Crea `rubaroca/rubenaroca-infra`, **público**, vacío (sin README ni licencia). Obtén su ID:

```powershell
gh api repos/rubaroca/rubenaroca-infra --jq .id
```

## 5. Identidades de Azure: PR en infra-platform

En `C:\Github\infra-platform`, rama nueva, edita `terraform/terraform.tfvars` y pon el ID en `rubenaroca`:

```hcl
rubenaroca = {
  repository    = "rubenaroca-infra"
  repository_id = 123456789
}
```

PR, espera los checks, squash merge y aprueba el apply. Crea el contenedor de estado, las identidades de plan y apply y sus credenciales federadas. (Este PR también trae `bootstrap/03-github-project.ps1`.)

## 6. Publicar los módulos

En `C:\Github\infra-modules`, rama nueva con los módulos `cloudflare-zone` y `cloudflare-dns` y el `modules/README.md`. PR, squash merge y después, desde main actualizado:

```powershell
git checkout main; git pull
git tag -a cloudflare-zone/v0.1.1 -m "cloudflare-zone v0.1.1"
git tag -a cloudflare-dns/v0.1.1 -m "cloudflare-dns v0.1.1"
git push origin cloudflare-zone/v0.1.1 cloudflare-dns/v0.1.1
```

Los tags son inmutables: si te equivocas, sube la siguiente versión.

## 7. El repo en tu equipo

```powershell
cd C:\Github
git clone https://github.com/rubaroca/rubenaroca-infra.git
```

Copia dentro el contenido de `rubenaroca-infra` (incluidos los ficheros ocultos `.github`, `.gitignore`…): descomprime `fase-2/rubenaroca-infra.zip` o pídeselo a Claude. Edita `terraform\terraform.tfvars` con los dos IDs del paso 1. Genera `backend.hcl` con la salida de infra-platform:

```powershell
cd C:\Github\infra-platform\terraform
terraform init "-backend-config=backend.hcl"
$b = terraform output -json backends | ConvertFrom-Json
$c = $b.'rubenaroca-infra'
@"
storage_account_name = "$($c.storage_account_name)"
container_name       = "$($c.container_name)"
key                  = "$($c.key)"
"@ | Set-Content C:\Github\rubenaroca-infra\terraform\backend.hcl -Encoding utf8NoBOM
```

## 8. Plan en local

Con el token de **escritura** solo en esta sesión de PowerShell:

```powershell
cd C:\Github\rubenaroca-infra\terraform
az login --tenant 5ecdb589-802b-4260-bf02-13f6e4ab5301
$env:CLOUDFLARE_API_TOKEN = Read-Host "Token de escritura"
terraform init "-backend-config=backend.hcl"
terraform providers lock -platform=linux_amd64 -platform=windows_amd64
terraform plan "-out=plan.tfplan"
```

Debe decir `1 to import` y 8 a crear: 5 ajustes de zona, DNSSEC, el registro DMARC y Email Routing (más, quizá, 1 cambio en la zona importada). Si coincide, no hace falta aplicar en local: lo hará el CI.

```powershell
Remove-Item Env:CLOUDFLARE_API_TOKEN
```

## 9. Configurar GitHub y subir

```powershell
cd C:\Github\infra-platform
pwsh -ExecutionPolicy Bypass -File .\bootstrap\03-github-project.ps1 -Repo rubenaroca-infra
```

Te pide los dos tokens (no se ven al pegarlos). Después, el primer push a main (sin PR, porque todavía no hay ruleset):

```powershell
cd C:\Github\rubenaroca-infra
git add -A
git commit -m "feat: zona, DNS y Email Routing de rubenaroca.com"
git push -u origin main
```

En GitHub > Actions, abre la ejecución de `terraform-apply`: el job de plan se ejecuta solo y el de apply espera tu aprobación (Review deployments). Revisa el plan y aprueba.

## 10. Ruleset y correo

```powershell
cd C:\Github\infra-platform
pwsh -ExecutionPolicy Bypass -File .\bootstrap\03-github-project.ps1 -Repo rubenaroca-infra -SkipSecrets
```

En Cloudflare > Correo electrónico > Email Routing > Direcciones de destino, añade tu Gmail y confirma el enlace que te llega. En Reglas de enrutamiento, crea `contacto@rubenaroca.com` (y las que quieras) hacia esa dirección. Prueba enviando un correo desde otra cuenta.

## Problemas conocidos

| Síntoma | Causa y solución |
| --- | --- |
| `error: ... already exists` al crear Email Routing | Quedó un MX o SPF antiguo en el apex: bórralo en el panel y repite el apply. |
| 403 en DNSSEC o Email Routing | Falta un permiso en el token de escritura (paso 3). |
| `terraform init` pide el lock | `.terraform.lock.hcl` debe estar en el repo (`providers lock` del paso 8). |
| Plan con cambio perpetuo en el TXT de DMARC | Diferencia de comillas del proveedor: pon el contenido entre comillas escapadas. |
