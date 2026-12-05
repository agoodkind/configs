# Declare release artifacts and checksums shared by deployment modules.

output "debian_cloud_image" {
  value = {
    url       = "https://cloud.debian.org/images/cloud/trixie/20261103-2651/debian-13-genericcloud-amd64-20261103-2651.qcow2"
    file_name = "debian-13-genericcloud-amd64-20261103-2651.qcow2"
    sha512    = "d25999de0770d4cde1be72c299ba3ad94eac7ea8fd4d18f8cc86c69df69337e2e8a91d64465a9bfd8f2a78c566fcbcb0842eacc91c09efdef72d719d9f13b535"
  }
}

output "debian_generic_image" {
  value = {
    url       = "https://cloud.debian.org/images/cloud/trixie/20261130-2678/debian-13-generic-amd64-20261130-2678.qcow2"
    file_name = "debian-13-generic-amd64-20261130-2678.qcow2"
    sha512    = "34df5beb4e112480ee30c205083cc0890ca2b9f27471b15dcf183799c3c5a547ce0b5fa75fcf1447a353ba077a9da1fee2820ef147027a977c57ffc3f8fe7af0"
  }
}

output "k3s" {
  value = {
    version = "v1.37.3+k3s1"
    url     = "https://github.com/k3s-io/k3s/releases/download/v1.37.3%2Bk3s1/k3s"
    sha256  = "08ff1663d3e1aa392785c3d8928a33b296ccb6753037e00b490ce35a9810ec3c"
  }
}

output "tack_store_images" {
  value = {
    foundationdb = "foundationdb/foundationdb:7.4.6@sha256:1db13771714a1b2cc565c893e2ba768b5a3c33d101c84f2f6fda32f075cc8763"
    yugabyte     = "yugabytedb/yugabyte:2024.2.8.0-b85@sha256:1a5b4be65d74563db7b2625fbbb302b4218539f4d729e35b8a4c78048e37a2e6"
    kafka        = "apache/kafka:4.2.0@sha256:9516fb7634bad307d17c33b589fde9023003b0cb761374f500002b980a3149b9"
    opensearch   = "opensearchproject/opensearch:3.8.0@sha256:fafe3fc3587088674669235575aa166228c48bdb940294a8cdbbc1da75236a40"
  }
}

output "foundationdb_images" {
  value = {
    "7.4.7" = "foundationdb/foundationdb:7.4.7@sha256:c13aed110fe17c6feb678f5dadc73dbcc2dbc42f2a3e952a877c116f63f052d3"
  }
}

output "tack_overlays" {
  value = {
    "fdb-overlay/fdb.bash"       = "45130a5e392489027ad03642678b65a8558a10069239ed9911868a61d6da6a7b"
    "yugabyte-overlay/yugabyted" = "5f6cba4648db9f644a9335a853b9fd1726c615c4d5f722e1425419cb72238f5f"
  }
}

output "cloudflared_image" {
  value = "docker.io/cloudflare/cloudflared@sha256:4955524aeaa379e154023d5a027c250f7b35041a2e7e950cf13f144bc9b9c5ba"
}

output "debian_lxc_template" {
  value = "debian-13-standard_13.1-2_amd64.tar.zst"
}
