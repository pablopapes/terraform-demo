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
  # token desde DIGITALOCEAN_TOKEN
}

resource "digitalocean_ssh_key" "demo" {
  name       = "${var.project_name}-key"
  public_key = file(pathexpand(var.ssh_public_key_path))
}

resource "digitalocean_vpc" "demo" {
  name     = "${var.project_name}-vpc"
  region   = var.region
  ip_range = "10.10.10.0/24"
}

resource "digitalocean_droplet" "web" {
  count = var.droplet_count

  name     = "${var.project_name}-web-${count.index + 1}"
  image    = var.droplet_image
  region   = var.region
  size     = var.droplet_size
  vpc_uuid = digitalocean_vpc.demo.id
  ssh_keys = [digitalocean_ssh_key.demo.fingerprint]
  tags     = ["demo", "web"]

  user_data = templatefile("${path.module}/cloud-init.yaml", {
    server_index = count.index + 1
  })
}

resource "digitalocean_loadbalancer" "demo" {
  name     = "${var.project_name}-lb"
  region   = var.region
  vpc_uuid = digitalocean_vpc.demo.id

  forwarding_rule {
    entry_port      = 80
    entry_protocol  = "http"
    target_port     = 80
    target_protocol = "http"
  }

  healthcheck {
    port                     = 80
    protocol                 = "http"
    path                     = "/"
    check_interval_seconds   = 10
    response_timeout_seconds = 5
    healthy_threshold        = 3
    unhealthy_threshold      = 3
  }

  droplet_ids = digitalocean_droplet.web[*].id
}

resource "digitalocean_firewall" "web" {
  name        = "${var.project_name}-fw"
  droplet_ids = digitalocean_droplet.web[*].id

  inbound_rule {
    protocol                  = "tcp"
    port_range                = "80"
    source_load_balancer_uids = [digitalocean_loadbalancer.demo.id]
  }

  inbound_rule {
    protocol         = "tcp"
    port_range       = "22"
    source_addresses = var.allowed_ssh_ips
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

  outbound_rule {
    protocol              = "icmp"
    destination_addresses = ["0.0.0.0/0", "::/0"]
  }
}