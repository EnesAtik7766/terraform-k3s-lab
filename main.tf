variable "project" { type = string }

provider "google" {
  project = var.project
  region  = "europe-west4"
  zone    = "europe-west4-a"
}

resource "google_compute_network" "vpc" {
  name                    = "tf-vpc"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "subnet" {
  name          = "tf-subnet"
  network       = google_compute_network.vpc.id
  ip_cidr_range = "10.20.0.0/24"
}

resource "google_compute_firewall" "internal" {
  name          = "tf-allow-internal"
  network       = google_compute_network.vpc.id
  source_ranges = ["10.20.0.0/24"]
  allow { protocol = "tcp" }
  allow { protocol = "udp" }
  allow { protocol = "icmp" }
}

resource "google_compute_firewall" "iap_ssh" {
  name          = "tf-allow-iap-ssh"
  network       = google_compute_network.vpc.id
  source_ranges = ["35.235.240.0/20"]
  allow {
    protocol = "tcp"
    ports    = ["22"]
  }
}

resource "google_compute_router" "router" {
  name    = "tf-router"
  network = google_compute_network.vpc.id
}

resource "google_compute_router_nat" "nat" {
  name                               = "tf-nat"
  router                             = google_compute_router.router.name
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"
}

resource "random_password" "token" {
  length  = 32
  special = false
}

locals {
  server = "curl -sfL https://get.k3s.io | K3S_TOKEN=${random_password.token.result} sh -s - server"
  agent  = "curl -sfL https://get.k3s.io | K3S_URL=https://10.20.0.10:6443 K3S_TOKEN=${random_password.token.result} sh -"
  nodes = {
    "tf-server" = { ip = "10.20.0.10", script = local.server }
    "tf-agent1" = { ip = "10.20.0.11", script = local.agent }
    "tf-agent2" = { ip = "10.20.0.12", script = local.agent }
  }
}

resource "google_compute_instance" "node" {
  for_each     = local.nodes
  name         = each.key
  machine_type = "e2-medium"

  boot_disk {
    initialize_params { image = "debian-cloud/debian-12" }
  }

  network_interface {
    subnetwork = google_compute_subnetwork.subnet.id
    network_ip = each.value.ip
  }

  metadata_startup_script = each.value.script
  depends_on              = [google_compute_router_nat.nat]
}