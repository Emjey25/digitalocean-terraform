variable "name" {
  description = "MongoDB cluster name"
  type        = string
}

variable "region" {
  description = "DigitalOcean region"
  type        = string
}

variable "cluster_size" {
  description = "Number of nodes in the cluster"
  type        = number
  default     = 3
}

variable "size" {
  description = "Droplet size (e.g., db-s-1vcpu-1gb)"
  type        = string
  default     = "db-s-1vcpu-1gb"
}

variable "mongodb_version" {
  description = "MongoDB version"
  type        = string
  default     = "7"
}

variable "vpc_uuid" {
  description = "VPC UUID to attach"
  type        = string
}

variable "allowed_droplet_ips" {
  description = "Droplet IPs allowed to connect to MongoDB"
  type        = list(string)
  default     = []
}

variable "app_droplet_id" {
  description = "ID of the app droplet to allow"
  type        = string
}