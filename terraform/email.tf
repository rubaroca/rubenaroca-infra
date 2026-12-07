# Email Routing: activa el servicio y publica y bloquea sus registros MX y SPF.
# La dirección de destino y las reglas de reenvío se crean en el panel de Cloudflare
# (Email > Email Routing): llevan tu correo personal y este repo es público. Se
# traen a Terraform en la fase 4 (módulo email-baseline) sin exponerlo.
resource "cloudflare_email_routing_dns" "this" {
  zone_id = module.zone.zone_id
  name    = var.domain
}
