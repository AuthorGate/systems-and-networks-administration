# Legacy Hospital Information System (HIS) - a plain Java JAR, NOT containerized.
# Nomad's "java" task driver runs it directly: this is the "legacy application" use case.

job "his" {
  datacenters = ["hospital-dc1"]
  type        = "service"

  # Rolling update: one instance at a time, roll back automatically if unhealthy.
  update {
    max_parallel     = 1
    min_healthy_time = "30s"
    healthy_deadline = "5m"
    auto_revert      = true
  }

  group "his" {
    count = 2 # two copies on two different machines

    # Never put both copies on the same machine.
    constraint {
      operator = "distinct_hosts"
      value    = "true"
    }

    network {
      port "http" {
        to = 8080
      }
    }

    service {
      name     = "his"
      port     = "http"
      provider = "nomad"

      check {
        type     = "http"
        path     = "/health"
        interval = "10s"
        timeout  = "2s"
      }
    }

    # If a copy crashes, restart it locally; if that keeps failing, reschedule elsewhere.
    restart {
      attempts = 3
      interval = "5m"
      delay    = "15s"
      mode     = "fail"
    }

    task "his-app" {
      driver = "java"

      config {
        jar_path    = "local/his.jar"
        jvm_options = ["-Xms256m", "-Xmx768m"]
      }

      # The JAR is pulled from the hospital's own internal file server.
      artifact {
        source      = "http://files.hospital.local/his/his-2.4.jar"
        destination = "local/"
      }

      # DB password lives in Nomad Variables, never in the job file.
      template {
        data        = <<EOH
{{ with nomadVar "nomad/jobs/his" }}DB_PASSWORD={{ .db_password }}{{ end }}
EOH
        destination = "secrets/his.env"
        env         = true
      }

      resources {
        cpu    = 500 # MHz
        memory = 1024 # MB
      }
    }
  }
}
