# Host placement for this Tack deployment.
variable "placement_host" {
  description = "Host settings directory used for Tack qa guests."
  type        = string
  const       = true
  default     = "suburban"
}

output "placement" { value = module.suburban_host }
