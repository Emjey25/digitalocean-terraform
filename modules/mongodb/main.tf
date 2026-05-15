terraform {
  required_providers {
    digitalocean = {
      source = "digitalocean/digitalocean"
    }
  }
}

resource "digitalocean_database_cluster" "this" {
  name                = var.name
  engine              = "mongodb"
  version             = var.mongodb_version
  size                = var.size
  region              = var.region
  node_count          = var.cluster_size
  private_network_uuid = var.vpc_uuid

  tags = ["managed"]
}

resource "digitalocean_database_firewall" "this" {
  cluster_id = digitalocean_database_cluster.this.id

  rule {
    type  = "droplet"
    value = var.app_droplet_id
  }

  dynamic "rule" {
    for_each = var.allowed_droplet_ips
    content {
      type  = "ip_addr"
      value = rule.value
    }
  }
}

output "cluster_id" {
  value = digitalocean_database_cluster.this.id
}

output "cluster_urn" {
  value = digitalocean_database_cluster.this.urn
}

output "connection_uri" {
  value       = digitalocean_database_cluster.this.private_uri
  sensitive   = true
  description = "MongoDB private connection URI"
}

output "database_password" {
  value       = digitalocean_database_cluster.this.password
  sensitive   = true
  description = "MongoDB admin password"
}