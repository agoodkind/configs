# Monitoring receivers and senders use these ports for encrypted telemetry.

output "grpc_port" {
  value = 14317
}

output "http_port" {
  value = 14318
}

output "syslog_port" {
  value = 6514
}
