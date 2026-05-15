variable "do_token" {
  description = "DigitalOcean API token"
  type        = string
  sensitive   = true
}

variable "project_name" {
  description = "Project name"
  type        = string
  default     = "secure-app"
}

variable "region" {
  description = "DigitalOcean region"
  type        = string
  default     = "nyc3"
}

variable "ssh_fingerprints" {
  description = "SSH key fingerprints for droplet access"
  type        = list(string)
  default     = []
}

variable "allowed_cidrs" {
  description = "CIDRs allowed by firewall"
  type        = list(string)
  default     = []
}

variable "droplet_size" {
  description = "Droplet size"
  type        = string
  default     = "s-1vcpu-1gb"
}

variable "app_user_data" {
  description = "Cloud-init script for app server"
  type        = string
  default     = ""
}