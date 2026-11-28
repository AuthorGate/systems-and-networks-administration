# Nightly encrypted backup of the PACS images at 02:00 using restic (batch job on a schedule).
# "periodic" = Nomad acts as a smart cron: if the machine dies, the run is placed elsewhere.

job "nightly-backup" {
  datacenters = ["hospital-dc1"]
  type        = "batch"

  periodic {
    crons            = ["0 2 * * *"]
    prohibit_overlap = true
  }

  group "backup" {
    constraint {
      attribute = "${node.class}"
      value     = "storage"
    }

    volume "images" {
      type      = "host"
      source    = "pacs-data"
      read_only = true # the backup can read but never modify the images
    }

    volume "repo" {
      type      = "host"
      source    = "backup-repo"
      read_only = false
    }

    restart {
      attempts = 2
      interval = "1h"
      delay    = "5m"
      mode     = "fail"
    }

    task "restic" {
      driver = "docker"

      config {
        image = "restic/restic:latest"
        args  = ["-r", "/repo", "backup", "/data"]
      }

      volume_mount {
        volume      = "images"
        destination = "/data"
      }

      volume_mount {
        volume      = "repo"
        destination = "/repo"
      }

      template {
        data        = <<EOH
{{ with nomadVar "nomad/jobs/nightly-backup" }}RESTIC_PASSWORD={{ .restic_password }}{{ end }}
EOH
        destination = "secrets/restic.env"
        env         = true
      }

      resources {
        cpu    = 500
        memory = 512
      }
    }
  }
}
