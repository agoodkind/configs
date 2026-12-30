# This file declares cluster identity, namespace, OTLP endpoint, and pod scrape inputs that cluster workspaces pass to modules/kubernetes/otel-agent.

variable "cluster_name" {
  type = string
}

variable "namespace" {
  type    = string
  default = "monitoring"
}

variable "create_namespace" {
  type    = bool
  default = true
}

variable "otlp_endpoint" {
  type    = string
  default = "otel.vmnet.collingwood.goodkind.io:4317"
}

variable "scrape_namespaces" {
  type    = list(string)
  default = []
}

variable "scrape_interval" {
  type    = string
  default = "30s"
}
