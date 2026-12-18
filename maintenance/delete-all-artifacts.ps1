$repo = gh repo view --json nameWithOwner --jq .nameWithOwner
Write-Host "Repo: $repo"

$ids = gh api "repos/$repo/actions/artifacts" --paginate --jq '.artifacts[].id'
Write-Host "Found $($ids.Count) artifacts"

$ids | ForEach-Object -ThrottleLimit 8 -Parallel {
	gh api -X DELETE "repos/$using:repo/actions/artifacts/$_" | Out-Null
	Write-Host "Deleted $_"
}
