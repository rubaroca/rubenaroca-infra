# La zona ya existe: Cloudflare la creó al transferir el dominio. El bloque import
# la adopta en el estado y no hace nada una vez adoptada.
import {
  to = module.zone.cloudflare_zone.this
  id = var.cloudflare_zone_id
}

module "zone" {
  #checkov:skip=CKV_TF_1:Módulo propio fijado por tag inmutable (ruleset de tags de infra-modules); un SHA no añade nada y rompería Dependabot.
  source = "git::https://github.com/rubaroca/infra-modules.git//modules/cloudflare-zone?ref=cloudflare-zone/v0.1.1"

  name       = var.domain
  account_id = var.cloudflare_account_id
}

# Sin web por ahora: el dominio no publica A, AAAA ni CNAME. Solo el correo y la
# política anti suplantación. Cuando haya sitio (fase 4), sus registros se añaden aquí.
module "dns" {
  #checkov:skip=CKV_TF_1:Módulo propio fijado por tag inmutable (ruleset de tags de infra-modules); un SHA no añade nada y rompería Dependabot.
  source = "git::https://github.com/rubaroca/infra-modules.git//modules/cloudflare-dns?ref=cloudflare-dns/v0.2.0"

  zone_id = module.zone.zone_id

  records = {
    # El dominio solo recibe correo (Email Routing) y no envía: se rechaza todo lo
    # que se haga pasar por él. Si algún día envías como @rubenaroca.com desde Gmail
    # u otro servicio, configura antes SPF y DKIM de ese servicio y relaja esta política.
    dmarc = {
      name    = "_dmarc.${var.domain}"
      type    = "TXT"
      content = "v=DMARC1; p=reject; adkim=s; aspf=s;"
      comment = "Dominio solo de recepción. Gestionado por Terraform."
    }

    # Sin web no hay certificados que emitir: ninguna CA puede emitir para el dominio.
    # Cuando haya sitio (fase 4, hosting), se sustituye por las CA que use Cloudflare.
    caa_issue = {
      name    = var.domain
      type    = "CAA"
      caa     = { tag = "issue", value = ";" }
      comment = "Sin web: nadie puede emitir certificados. Gestionado por Terraform."
    }
    caa_issuewild = {
      name    = var.domain
      type    = "CAA"
      caa     = { tag = "issuewild", value = ";" }
      comment = "Sin web: nadie puede emitir certificados. Gestionado por Terraform."
    }
  }
}
