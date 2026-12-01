# One node-exporter on EVERY machine (type "system"): CPU, RAM, disk, UPS-friendly health data.
# When a new machine joins the cluster, Nomad starts this job on it automatically.

job "node-exporter" {
  datacenters = ["hospital-dc1"]
  type        = "system"

  group "exporter" {
    network {
      mode = "host"
      port "metrics" {
        static = 9100
      }
    }

    service {
      name     = "node-exporter"
      port     = "metrics"
      provider = "nomad"
    }

    task "exporter" {
      driver = "docker"

      config {
        image        = "prom/node-exporter:latest"
        network_mode = "host"
        ports        = ["metrics"]
      }

      resources {
        cpu    = 100
        memory = 64
      }
    }
  }
}
