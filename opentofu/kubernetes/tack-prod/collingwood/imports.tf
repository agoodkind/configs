# This file defines one-time resource imports that kubernetes/tack-prod/collingwood uses to adopt existing Namespace/tack during cluster cutover.

import {
  to = kubernetes_namespace_v1.tack
  id = "tack"
}
