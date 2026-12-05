# Host placement for this Tack deployment.
variable "placement_host" {
  description = "Host settings directory used for Tack prod guests."
  type        = string
  const       = true
  default     = "vp6670"
}
