terraform {
  required_providers {
    digitalocean = {
      source = "digitalocean/digitalocean"
    }
  }
}

locals {
  inbound_rules = flatten([
    for _protocol, _ports in var.allowed_ports : [
      for port in _ports : {
        protocol   = _protocol
        port_range = port
      }
    ]
  ])
}

resource "digitalocean_firewall" "this" {
  name = var.name

  dynamic "inbound_rule" {
    for_each = local.inbound_rules
    content {
      protocol         = inbound_rule.value.protocol
      port_range      = inbound_rule.value.port_range
      source_addresses = var.allowed_ipv4
    }
  }

  outbound_rule {
    protocol              = "tcp"
    port_range            = "53"
    destination_addresses = ["0.0.0.0/0"]
  }

  outbound_rule {
    protocol              = "udp"
    port_range            = "53"
    destination_addresses = ["0.0.0.0/0"]
  }

  outbound_rule {
    protocol              = "tcp"
    port_range            = "80"
    destination_addresses = ["0.0.0.0/0"]
  }

  outbound_rule {
    protocol              = "tcp"
    port_range            = "443"
    destination_addresses = ["0.0.0.0/0"]
  }

  droplet_ids = var.droplet_ids
  tags        = var.tags
}