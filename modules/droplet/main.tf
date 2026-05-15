terraform {
  required_providers {
    digitalocean = {
      source = "digitalocean/digitalocean"
    }
  }
}

resource "digitalocean_droplet" "this" {
  name       = var.name
  size       = var.size
  image      = var.image
  region     = var.region
  vpc_uuid   = var.vpc_uuid
  ssh_keys   = var.ssh_keys
  user_data  = var.user_data != "" ? var.user_data : null
  tags       = var.tags

  lifecycle {
    create_before_destroy = true
  }
}