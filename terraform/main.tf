terraform {
  required_version = ">= 1.17.3"

  required_providers {
    hcloud = {
      source  = "hetznercloud/hcloud"
      version = "~> 1.72"
    }
  }
}

# The API token is read from the HCLOUD_TOKEN environment variable.
provider "hcloud" {}

variable "ssh_public_key_path" {
  description = "Path to the PUBLIC key that will be uploaded to Hetzner"
  type        = string
  default     = "~/.ssh/ia-agents.pub"
}

resource "hcloud_ssh_key" "main" {
  name       = "ia-agents"
  public_key = file(pathexpand(var.ssh_public_key_path))
}

resource "hcloud_firewall" "main" {
  name = "ia-agents"

  # Inbound traffic is dropped unless a rule below allows it.
  rule {
    description = "SSH"
    direction   = "in"
    protocol    = "tcp"
    port        = "22"
    source_ips  = ["0.0.0.0/0", "::/0"]
  }

  rule {
    description = "HTTP"
    direction   = "in"
    protocol    = "tcp"
    port        = "80"
    source_ips  = ["0.0.0.0/0", "::/0"]
  }

  rule {
    description = "HTTPS"
    direction   = "in"
    protocol    = "tcp"
    port        = "443"
    source_ips  = ["0.0.0.0/0", "::/0"]
  }

  rule {
    description = "HTTP/3 (QUIC)"
    direction   = "in"
    protocol    = "udp"
    port        = "443"
    source_ips  = ["0.0.0.0/0", "::/0"]
  }

  rule {
    description = "Ping"
    direction   = "in"
    protocol    = "icmp"
    source_ips  = ["0.0.0.0/0", "::/0"]
  }
}

resource "hcloud_server" "main" {
  name         = "ia-agents"
  server_type  = "cx23"
  location     = "fsn1"
  image        = "ubuntu-24.04"
  ssh_keys     = [hcloud_ssh_key.main.id]
  firewall_ids = [hcloud_firewall.main.id]

  # Changing the SSH key list would destroy and recreate the server; ignore it.
  lifecycle {
    ignore_changes = [ssh_keys]
  }
}
