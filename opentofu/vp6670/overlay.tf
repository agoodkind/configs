# This file defines Proxmox overlay settings that vp6670 uses to select an overlay commit and retained container roles.

locals {
  overlay_commit = "c6427c4f65394859840db51ce3a05fbbf8f9dd82"

  hostnic_retained_roles = [
    "PVEAdmin",
    "SysModify",
    "PVEVMAdmin",
    "ScopedAcmeCertificate",
    "ScopedContainerFeatures",
    "ScopedGuestExec",
    "ScopedVsock",
  ]
}
