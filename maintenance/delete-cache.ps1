$repo = gh repo view --json nameWithOwner --jq .nameWithOwner
Write-Host "Repo: $repo"

$ids = gh api "repos/$repo/actions/caches" --paginate --jq '.actions_caches[].id'
Write-Host "Found $($ids.Count) caches"

$ids | ForEach-Object -ThrottleLimit 8 -Parallel {
	gh api -X DELETE "repos/$using:repo/actions/caches/$_" | Out-Null
	Write-Host "Deleted cache $_"
}
