# This filter extracts production TiDB checkpoint metadata for local monitoring on SeaweedFS.
if .spec.backupMode != "log" or .spec.s3.bucket != "tack-backups"
   or (.spec.s3.prefix | test("\\Atack-prod/tidb/logs/log-[0-9t-]+\\z") | not)
then error("Unexpected production TiDB log backup location")
else .spec.s3.prefix, .status.phase, .status.logCheckpointTs
end
