# PACS: stores medical images (X-ray, CT) using the open-source Orthanc DICOM server.
# Stateful: pinned to "storage" machines and mounts a persistent host volume.

job "pacs" {
  datacenters = ["hospital-dc1"]
  type        = "service"

  group "pacs" {
    count = 1

    constraint {
      attribute = "${node.class}"
      value     = "storage"
    }

    volume "images" {
      type      = "host"
      source    = "pacs-data"
      read_only = false
    }

    network {
      port "dicom" {
        static = 4242 # imaging devices expect this fixed DICOM port
      }
      port "web" {
        to = 8042
      }
    }

    service {
      name     = "pacs-web"
      port     = "web"
      provider = "nomad"

      check {
        type     = "tcp"
        interval = "15s"
        timeout  = "3s"
      }
    }

    task "orthanc" {
      driver = "docker"

      config {
        image = "orthancteam/orthanc:latest" # pin an exact version in production
        ports = ["dicom", "web"]
      }

      volume_mount {
        volume      = "images"
        destination = "/var/lib/orthanc/db"
      }

      resources {
        cpu    = 1000
        memory = 2048
      }
    }
  }
}
