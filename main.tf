terraform {
  required_version = ">= 1.14"

  required_providers {
    digitalocean = {
      source = "digitalocean/digitalocean"
    }
  }
}

provider "digitalocean" {
  token = var.do_token
}

module "vpc" {
  source = "./modules/vpc"

  name        = "${var.project_name}-vpc"
  region      = var.region
  description = "Private VPC for ${var.project_name}"
  ip_range    = "10.0.0.0/16"
}

module "mongodb" {
  source = "./modules/mongodb"

  name      = "${var.project_name}-mongo"
  region    = var.region
  size      = "db-s-1vcpu-1gb"
  mongodb_version = "7"
  vpc_uuid  = module.vpc.vpc_uuid
  app_droplet_id = module.app_droplet.droplet_id
}

module "app_droplet" {
  source = "./modules/droplet"

  name      = "${var.project_name}-app"
  region    = var.region
  size      = var.droplet_size
  image     = "ubuntu-24-04-x64"
  vpc_uuid  = module.vpc.vpc_uuid
  ssh_keys  = var.ssh_fingerprints
  user_data = var.app_user_data
  tags      = ["app"]
}

module "firewall" {
  source = "./modules/firewall"

  name            = "${var.project_name}-fw"
  droplet_ids     = [module.app_droplet.droplet_id]

  allowed_ipv4 = var.allowed_cidrs
  allowed_ports = {
    tcp = ["22", "80", "443"]
  }
}

output "droplet_ip" {
  value = module.app_droplet.ipv4_address
  description = "Public IP of the app droplet"
}

output "mongodb_private_uri" {
  value       = module.mongodb.connection_uri
  sensitive   = true
  description = "MongoDB private connection URI"
}
