# This file derives cloudflared connector templates, revision hashes, and Deployment manifests from constants in deployments.tf.

locals {
  connectors = {
    for key, port in local.connector_ports : key => port
    if key == local.primary_connector_key || var.connector_count == local.dual_connector_count
  }

  pod_templates = {
    for connector, port in local.connectors : connector => {
      metadata = {
        labels = {
          app = format(local.connector_name_format, var.connector_prefix, connector)
        }
      }
      spec = {
        hostNetwork                  = local.host_network_enabled
        dnsPolicy                    = local.dns_policy
        dnsConfig                    = { nameservers = var.guest.dns_servers }
        automountServiceAccountToken = local.automount_token_enabled
        affinity = {
          podAntiAffinity = {
            preferredDuringSchedulingIgnoredDuringExecution = [
              {
                weight = local.zone_anti_affinity_weight
                podAffinityTerm = {
                  topologyKey = local.zone_topology_key
                  labelSelector = {
                    matchLabels = {
                      (local.part_of_label_key) = var.connector_prefix
                    }
                  }
                }
              },
              {
                weight = local.host_anti_affinity_weight
                podAffinityTerm = {
                  topologyKey = local.host_topology_key
                  labelSelector = {
                    matchLabels = {
                      (local.part_of_label_key) = var.connector_prefix
                    }
                  }
                }
              },
            ]
          }
        }
        securityContext = {
          runAsUser    = local.pod_uid_gid
          runAsGroup   = local.pod_uid_gid
          fsGroup      = local.pod_uid_gid
          runAsNonRoot = local.run_as_non_root
        }
        containers = [{
          name  = local.container_name
          image = local.image
          args = concat(
            local.args_before_metrics,
            [format(local.metrics_address_format, port)],
            local.args_after_metrics,
          )
          securityContext = {
            allowPrivilegeEscalation = local.allow_privilege_escalation
            readOnlyRootFilesystem   = local.read_only_root_filesystem
            capabilities             = { drop = local.dropped_capabilities }
          }
          startupProbe = {
            httpGet          = { host = local.probe_host, path = local.probe_path, port = port }
            periodSeconds    = local.startup_period_seconds
            timeoutSeconds   = local.probe_timeout_seconds
            failureThreshold = local.startup_failure_threshold
          }
          readinessProbe = {
            httpGet          = { host = local.probe_host, path = local.probe_path, port = port }
            periodSeconds    = local.readiness_period_seconds
            timeoutSeconds   = local.probe_timeout_seconds
            failureThreshold = local.readiness_failure_threshold
          }
          livenessProbe = {
            httpGet          = { host = local.probe_host, path = local.probe_path, port = port }
            periodSeconds    = local.liveness_period_seconds
            timeoutSeconds   = local.probe_timeout_seconds
            failureThreshold = local.liveness_failure_threshold
          }
          volumeMounts = [{
            name      = local.token_volume_name
            mountPath = local.token_mount_path
            readOnly  = local.token_mount_read_only
          }]
        }]
        volumes = [{
          name = local.token_volume_name
          secret = {
            secretName  = local.token_secret_name
            defaultMode = local.token_secret_mode
          }
        }]
      }
    }
  }

  revisions = {
    for connector, template in local.pod_templates : connector => substr(
      sha256(jsonencode({
        template      = template
        tunnel_id     = var.tunnel_id
        token_version = var.token_version
      })),
      local.revision_prefix_start,
      local.revision_prefix_length,
    )
  }

  deployments = {
    for connector, template in local.pod_templates : connector => {
      apiVersion = local.deployment_api_version
      kind       = local.deployment_kind
      metadata = {
        name      = format(local.connector_name_format, var.connector_prefix, connector)
        namespace = var.namespace
      }
      spec = {
        replicas = local.deployment_replicas
        selector = { matchLabels = template.metadata.labels }
        strategy = {
          type = local.deployment_strategy_type
          rollingUpdate = {
            maxSurge       = local.deployment_max_surge
            maxUnavailable = local.deployment_max_unavailable
          }
        }
        template = merge(template, {
          metadata = {
            labels = merge(template.metadata.labels, {
              (local.part_of_label_key) = var.connector_prefix
              (var.revision_label)      = lookup(local.revisions, connector, local.primary_connector_key)
            })
          }
        })
      }
    }
  }
}
