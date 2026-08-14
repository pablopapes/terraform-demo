terraform {
  required_version = ">= 1.5"

  required_providers {
    digitalocean = {
      source  = "digitalocean/digitalocean"
      version = "~> 2.0"
    }
  }
}

provider "digitalocean" {
  # token tomado de la variable de entorno DIGITALOCEAN_TOKEN
}

resource "digitalocean_ssh_key" "demo" {
  name       = "${var.droplet_name}-key"
  public_key = file(pathexpand(var.ssh_public_key_path))
}

resource "digitalocean_droplet" "demo" {
  image     = var.droplet_image
  name      = var.droplet_name
  region    = var.region
  size      = var.droplet_size
  tags      = var.tags
  ssh_keys  = [digitalocean_ssh_key.demo.fingerprint]
  user_data = file("${path.module}/cloud-init.yaml")
}

resource "digitalocean_firewall" "demo" {
  name        = "${var.droplet_name}-fw"
  droplet_ids = [digitalocean_droplet.demo.id]

  inbound_rule {
    protocol         = "tcp"
    port_range       = "22"
    source_addresses = var.allowed_ssh_ips
  }

  inbound_rule {
    protocol         = "tcp"
    port_range       = "80"
    source_addresses = ["0.0.0.0/0", "::/0"]
  }

  outbound_rule {
    protocol              = "tcp"
    port_range            = "1-65535"
    destination_addresses = ["0.0.0.0/0", "::/0"]
  }

  outbound_rule {
    protocol              = "udp"
    port_range            = "1-65535"
    destination_addresses = ["0.0.0.0/0", "::/0"]
  }
}