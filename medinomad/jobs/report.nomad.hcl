# On-demand report generation (lab results, daily statistics...).
# "parameterized" = a reusable template. Staff (or the HIS) trigger a run with:
#   nomad job dispatch -meta report_type=daily_lab report-gen
# Each dispatch becomes its own short batch run, replacing a hand-made queue.

job "report-gen" {
  datacenters = ["hospital-dc1"]
  type        = "batch"

  parameterized {
    meta_required = ["report_type"]
  }

  group "report" {
    task "generate" {
      driver = "docker"

      config {
        # Placeholder image: the hospital's own report generator.
        image   = "registry.hospital.local/report-gen:1.0"
        command = "generate"
        args    = ["--type", "${NOMAD_META_report_type}"]
      }

      resources {
        cpu    = 300
        memory = 256
      }
    }
  }
}
