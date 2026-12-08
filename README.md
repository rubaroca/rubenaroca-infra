# rubenaroca-infra

Infraestructura de **rubenaroca.com** como código: zona de Cloudflare, TLS y DNSSEC, DNS y Email Routing. Usa los módulos versionados de [`infra-modules`](https://github.com/rubaroca/infra-modules) y guarda el estado en la Storage Account que crea [`infra-platform`](https://github.com/rubaroca/infra-platform) (no es público).

## Estado actual

- Dominio registrado y con DNS en Cloudflare.
- Sin sitio web: el dominio no publica A, AAAA ni CNAME. La web llega en la fase 4.
- Correo solo de recepción con Cloudflare Email Routing, reenviado al buzón personal.
- DMARC en `reject`: nadie puede enviar correo haciéndose pasar por el dominio.
- CAA `;`: ninguna CA puede emitir certificados para el dominio mientras no haya web.

## Estructura

| Ruta | Contenido |
| --- | --- |
| `terraform/main.tf` | Importa la zona y llama a los módulos `cloudflare-zone` y `cloudflare-dns`. |
| `terraform/email.tf` | Activa Email Routing (MX y SPF). |
| `terraform/terraform.tfvars` | IDs de cuenta y zona de Cloudflare (no son secretos). |
| `terraform/backend.hcl` | Dónde está el estado (nombre de la Storage Account: no es secreto). |
| `.github/workflows/` | CI en PR (lint, Checkov, plan) y apply en main con aprobación. |
| `docs/runbooks/bootstrap.md` | Puesta en marcha paso a paso. |
| `docs/adr/` | Decisiones. |

## Cómo se cambia algo

1. Rama, cambio y PR contra `main`.
2. El CI ejecuta `lint`, `checkov` y `plan` (identidad de Azure de solo lectura y token de Cloudflare de solo lectura) y comenta el plan en el PR.
3. Squash merge. El apply espera tu aprobación en el environment `prod` y se ejecuta con la identidad y el token de escritura.

## Seguridad

- Repo público: nunca se guardan correos personales, tokens ni IDs sensibles. El correo de destino se configura en el panel de Cloudflare.
- Tokens de Cloudflare con alcance mínimo, de solo esta zona: uno de lectura (secret del repo) y uno de escritura (secret del environment `prod`, que solo admite `main`).
- Azure con OIDC: sin secretos de larga vida.
- El plan no se publica como artefacto (el repo es público); el apply recalcula el plan.
