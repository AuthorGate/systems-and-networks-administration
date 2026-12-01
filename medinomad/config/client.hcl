# MediNomad - Nomad CLIENT configuration (run on every worker machine)
# Change node_class / meta per machine:
#   storage nodes  -> node_class = "storage"  (disks for PACS images + backups)
#   ward nodes     -> node_class = "ward"     (general application hosts)

datacenter = "hospital-dc1"
region     = "global"
data_dir   = "/opt/nomad/data"
bind_addr  = "0.0.0.0"
log_level  = "INFO"

client {
  enabled    = true
  node_class = "storage"

  servers = ["10.10.0.11:4647", "10.10.0.12:4647", "10.10.0.13:4647"]

  meta {
    building = "main"
    power    = "ups-backed"
  }

  # Persistent folders that jobs may mount (stateful data stays on this disk).
  host_volume "pacs-data" {
    path      = "/srv/pacs"
    read_only = false
  }

  host_volume "backup-repo" {
    path      = "/srv/backup"
    read_only = false
  }
}

plugin "docker" {
  config {
    allow_privileged = false
    volumes {
      enabled = true
    }
  }
}

tls {
  http = true
  rpc  = true

  ca_file   = "/etc/nomad.d/tls/ca.pem"
  cert_file = "/etc/nomad.d/tls/client.pem"
  key_file  = "/etc/nomad.d/tls/client-key.pem"
}

telemetry {
  prometheus_metrics = true
}
