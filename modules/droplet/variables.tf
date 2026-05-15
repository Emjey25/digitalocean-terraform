variable "name" {
  description = "Droplet name"
  type        = string
}

variable "region" {
  description = "DigitalOcean region"
  type        = string
}

variable "size" {
  description = "Droplet size slug"
  type        = string
  default     = "s-1vcpu-1gb"
}

variable "image" {
  description = "Droplet image slug"
  type        = string
  default     = "ubuntu-24-04-x64"
}

variable "vpc_uuid" {
  description = "VPC UUID"
  type        = string
}

variable "ssh_keys" {
  description = "List of SSH key fingerprints"
  type        = list(string)
  default     = []
}

variable "user_data" {
  description = "Cloud-init user data"
  type        = string
  default     = ""
}

variable "tags" {
  description = "Tags for the droplet"
  type        = list(string)
  default     = []
}

output "droplet_id" {
  value = digitalocean_droplet.this.id
}

output "ipv4_address" {
  value = digitalocean_droplet.this.ipv4_address
}

output "ipv4_address_private" {
  value = digitalocean_droplet.this.ipv4_address_private
}