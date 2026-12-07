# El token llega por la variable de entorno CLOUDFLARE_API_TOKEN: en Actions, el
# de plan o el de apply según el job; en local, el que exportes tú.
provider "cloudflare" {}
