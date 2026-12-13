# This file defines one-time Kubernetes imports that tack/prod uses to adopt live tack-app Deployment and Service resources without replacement.

import {
  to = module.tack_application.kubernetes_deployment_v1.application
  id = "tack/tack-app"
}

import {
  to = module.tack_application.kubernetes_service_v1.application
  id = "tack/tack-app"
}
