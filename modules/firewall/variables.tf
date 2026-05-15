variable "name" {
  description = "Name of the firewall"
  type        = string
}

variable "droplet_ids" {
  description = "IDs of droplets to attach"
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags to apply to firewall"
  type        = list(string)
  default     = []
}

variable "allowed_ipv4" {
  description = "Allowed CIDR blocks for inbound (whitelist approach)"
  type        = list(string)
  default     = []
}

variable "allowed_ports" {
  description = "Map of port rules: { \"ssh\" = [22], \"http\" = [80, 443] }"
  type        = map(list(string))
  default     = {}
}

output "firewall_id" {
  value = digitalocean_firewall.this.id
}