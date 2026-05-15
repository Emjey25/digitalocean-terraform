variable "name" {
  description = "Name of the VPC"
  type        = string
}

variable "region" {
  description = "DigitalOcean region"
  type        = string
}

variable "description" {
  description = "VPC description"
  type        = string
  default     = ""
}

variable "ip_range" {
  description = "VPC IP range (CIDR)"
  type        = string
  default     = "10.0.0.0/16"
}

output "vpc_uuid" {
  value       = digitalocean_vpc.this.id
  description = "VPC UUID"
}

output "vpc_name" {
  value       = digitalocean_vpc.this.name
  description = "VPC name"
}