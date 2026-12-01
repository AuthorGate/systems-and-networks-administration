# MediNomad: a resilient, offline-first hospital IT platform on HashiCorp Nomad

A design study that applies [HashiCorp Nomad](https://github.com/hashicorp/nomad) to a small hospital:
legacy Java HIS, PACS image server, nightly backups, on-demand reports, and monitoring, all on a
3-server cluster on the local network.

**Status:** partially tested. On one Ubuntu VM, `scripts/dev-demo.sh` validated all five jobs and ran the
monitoring job twice: it reported healthy and served metrics at `http://127.0.0.1:9100/metrics`
and Nomad restarted the task automatically after its container was stopped (screenshots are in
`paper/figures/`). The other jobs (HIS, PACS, backup, report) and node-failure tests (losing a whole
machine) have not been executed.

## Layout

| Path | What it is |
|---|---|
| `paper/main.tex`, `paper/main.pdf`, `paper/figures/` | The report (about 19 pages): study of Nomad, practical results with real screenshots, MediNomad proposal, security, evaluation table, appendices |
| `config/server.hcl` | Server agent config (3 servers, ACL, TLS) |
| `config/client.hcl` | Client agent config (node class, host volumes, Docker) |
| `jobs/his.nomad.hcl` | Legacy HIS as a Java JAR, 2 copies, rolling update with auto-revert |
| `jobs/pacs.nomad.hcl` | Orthanc DICOM server with persistent host volume |
| `jobs/monitor.nomad.hcl` | node-exporter on every machine (system job) |
| `jobs/backup.nomad.hcl` | Nightly restic backup (periodic batch job) |
| `jobs/report.nomad.hcl` | On-demand reports (parameterized batch job) |
| `config/dev.hcl` | Makes the dev agent match the jobs (datacenter `hospital-dc1`, node class, host volumes) |
| `scripts/dev-demo.sh` | One-laptop demo: dev agent + validate all jobs + run the monitoring job |
| `scripts/failure-test.sh` | Drain a node and watch services reschedule |

## Quick start (one machine)

```bash
# needs: nomad and docker installed
./scripts/dev-demo.sh        # starts a dev agent, validates jobs, runs monitor job
# UI: http://127.0.0.1:4646
```

## Real cluster

1. Install the `nomad` binary on 3 server machines and N client machines.
2. Put `config/server.hcl` / `config/client.hcl` in `/etc/nomad.d/`, adjust IPs, `node_class`, host volume paths, and TLS certificate paths.
3. Bootstrap ACLs: `nomad acl bootstrap`, then store secrets:
   `nomad var put nomad/jobs/his db_password=...` and `nomad var put nomad/jobs/nightly-backup restic_password=...`
4. Deploy: `nomad job run jobs/<file>.nomad.hcl`
5. Test failure handling: `./scripts/failure-test.sh <node-id>`

## Placeholders to replace

- `10.10.0.11-13`, `hospital-dc1`: your server IPs and datacenter name
- `files.hospital.local` (HIS JAR) and `registry.hospital.local` (report generator image): your internal servers
- `orthancteam/orthanc:latest`, `restic/restic:latest`, `prom/node-exporter:latest`: pin exact versions
