variable "domain" {
  description = "Dominio que gestiona este repositorio."
  type        = string
  default     = "rubenaroca.com"
}

variable "cloudflare_account_id" {
  description = "ID de la cuenta de Cloudflare (no es secreto)."
  type        = string
}

variable "cloudflare_zone_id" {
  description = "ID de la zona de Cloudflare, solo para importarla la primera vez (no es secreto)."
  type        = string
}
