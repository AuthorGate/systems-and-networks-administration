# Extra config for the ONE-LAPTOP demo (used by scripts/dev-demo.sh).
# `nomad agent -dev` defaults to datacenter "dc1", but every job in jobs/ targets
# "hospital-dc1". This file makes the dev agent match, and gives it the same
# node class and host volumes the PACS and backup jobs expect.

datacenter = "hospital-dc1"

client {
  node_class = "storage"

  host_volume "pacs-data" {
    path      = "/tmp/medinomad/pacs"
    read_only = false
  }

  host_volume "backup-repo" {
    path      = "/tmp/medinomad/backup"
    read_only = false
  }
}
