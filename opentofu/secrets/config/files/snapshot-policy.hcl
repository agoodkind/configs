# This file defines OpenBao policy rules that the Kubernetes snapshot agent uses to take Raft snapshots and read S3 upload credentials.
path "sys/storage/raft/snapshot" {
  capabilities = ["read"]
}

path "secret/data/secrets_service/s3_snapshot_credentials" {
  capabilities = ["read"]
}
