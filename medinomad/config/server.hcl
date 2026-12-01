# MediNomad - Nomad SERVER configuration (run on 3 machines: srv-1, srv-2, srv-3)
# Three servers = tolerates the loss of one server (Raft quorum = 2 of 3).

datacenter = "hospital-dc1"
region     = "global"
data_dir   = "/opt/nomad/data"
bind_addr  = "0.0.0.0"
log_level  = "INFO"

server {
  enabled          = true
  bootstrap_expect = 3

  # Servers find each other on the hospital LAN (no internet needed).
  server_join {
    retry_join = ["10.10.0.11", "10.10.0.12", "10.10.0.13"]
  }
}

# Access control: nothing runs or is read without a token.
acl {
  enabled = true
}

# Encrypt RPC/HTTP traffic. Certificates come from the hospital's internal CA.
tls {
  http = true
  rpc  = true

  ca_file   = "/etc/nomad.d/tls/ca.pem"
  cert_file = "/etc/nomad.d/tls/server.pem"
  key_file  = "/etc/nomad.d/tls/server-key.pem"

  verify_server_hostname = true
  verify_https_client    = false
}

telemetry {
  prometheus_metrics = true
}
