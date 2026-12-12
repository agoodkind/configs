# This file defines retained container roles that vp6670 uses for hostnic ACL configuration.

locals {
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
