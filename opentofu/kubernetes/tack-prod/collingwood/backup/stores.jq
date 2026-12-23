# This filter lists TiKV checkpoint files that SeaweedFS stores for production log backups.
if .ShouldDisplayLoadMore != false then error("Incomplete checkpoint listing")
else
  [.Entries[].FullPath | split("/") | last | select(test("\\A[0-9]+\\.ts\\z"))]
  | unique
  | if length == 3 then .[] else error("Expected three TiKV checkpoints, found \(length)") end
end
