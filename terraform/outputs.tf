output "zone_id" {
  description = "ID de la zona de Cloudflare."
  value       = module.zone.zone_id
}

output "name_servers" {
  description = "Servidores de nombres de la zona."
  value       = module.zone.name_servers
}

output "zone_status" {
  description = "Estado de la zona."
  value       = module.zone.status
}

output "dnssec_ds" {
  description = "Registro DS de DNSSEC."
  value       = module.zone.dnssec_ds
}
