# 0001. Sin web y correo solo de recepción

Fecha: 2026-12-07 · Estado: aceptada

## Contexto

rubenaroca.com salió de LucusHost y no hay sitio publicado. Los registros heredados (cPanel, webmail, FTP, SPF y DKIM de LucusHost) apuntan a un servidor que ya no se usa y dejan el correo sin entregar.

## Decisión

- No se publica ningún A, AAAA ni CNAME hasta la fase 4. Es lo más simple y no deja superficie expuesta.
- El correo se recibe con Cloudflare Email Routing y se reenvía al buzón personal. No se envía correo con el dominio.
- Por eso DMARC va en `p=reject` con alineación estricta.
- Los registros heredados se borran a mano una sola vez: no se importan a Terraform.

## Consecuencias

- Si se envía correo como @rubenaroca.com (por ejemplo desde Gmail), hay que configurar antes SPF y DKIM de ese servicio y relajar DMARC.
- La dirección de destino y las reglas de reenvío viven en el panel hasta la fase 4, porque llevan un correo personal y el repo es público.
