# This file defines one-time state address moves that shared/cloudflare-zero-trust uses to rename Terrakube WARP device profile to cloudflare-mesh in place.

moved {
  from = cloudflare_zero_trust_device_custom_profile.terrakube_headless
  to   = cloudflare_zero_trust_device_custom_profile.cloudflare_mesh
}
