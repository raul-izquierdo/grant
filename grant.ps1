<#
.SYNOPSIS
  Grant a team read ("pull") access to every repository in an organization.

USAGE
  Edit the variables $Org, $Token and $TeamName in this file, save, then run:
    .\grant-team-to-all-repos.ps1

REQUIREMENTS
  - PowerShell 7+ recommended (works on Windows PowerShell too).
  - $Token must be a PAT from an org owner with admin:org and repo scopes.
  - If your org uses SAML/SSO, the token owner must be SSO-authorized.
SECURITY NOTE
  Storing a PAT in a file is sensitive. Restrict file permissions and avoid committing it to VCS.
#>

# ======= Edit these three values directly in the script =======
$Org = "org-name"                         # <-- REPLACE with your organization slug
$Token = "github-token-here"       # <-- REPLACE with an org-owner PAT (admin:org + repo)
$TeamName = "team-name-here"                     # <-- REPLACE with the exact team name
# ============================================================

if (-not $Org -or -not $Token -or -not $TeamName) {
  Write-Error "Please set $Org, $Token and $TeamName variables at the top of this script."
  exit 1
}

function Get-Paged {
  param([string]$BaseUrl)
  $page = 1
  $all = @()
  while ($true) {
    # choose separator depending on whether BaseUrl already has query params
    if ($BaseUrl -match '\?') { $sep = "&" } else { $sep = "?" }
    $url = "$BaseUrl${sep}per_page=100&page=$page"
    try {
      $resp = Invoke-RestMethod -Uri $url -Headers @{ Authorization = "token $Token"; Accept = "application/vnd.github+json" } -ErrorAction Stop
    } catch {
      Write-Error "Failed request to $url : $($_.Exception.Message)"
      break
    }
    if ($null -eq $resp -or $resp.Count -eq 0) { break }
    $all += $resp
    $page++
  }
  return $all
}

Write-Host "Finding team slug for '$TeamName' in org '$Org'..."
$teams = Get-Paged -BaseUrl "https://api.github.com/orgs/$Org/teams"
$team = $teams | Where-Object { $_.name -eq $TeamName }
if (-not $team) {
  Write-Error "Team '$TeamName' not found in organization $Org. Check the team name or create the team first."
  exit 1
}
$team_slug = $team.slug
Write-Host "Using team slug: $team_slug"

Write-Host "Listing repositories for org $Org..."
$repos = Get-Paged -BaseUrl "https://api.github.com/orgs/$Org/repos?type=all"
if ($repos.Count -eq 0) {
  Write-Host "No repositories found in $Org."
  exit 0
}

foreach ($r in $repos) {
  $repo = $r.name
  Write-Host "Granting 'pull' for team '$team_slug' on $Org/$repo"
  $body = @{ permission = "pull" } | ConvertTo-Json
  $uri = "https://api.github.com/orgs/$Org/teams/$team_slug/repos/$Org/$repo"
  try {
    Invoke-RestMethod -Method Put -Uri $uri -Headers @{ Authorization = "token $Token"; Accept = "application/vnd.github+json" } -Body $body -ContentType "application/json" -ErrorAction Stop | Out-Null
  } catch {
    # Use ${repo} to avoid the $repo: parsing ambiguity
    $err = $_.Exception.Message
    Write-Warning "Failed to set permission on ${repo}: $err"
  }
  # small sleep to be gentle with rate limits
  Start-Sleep -Milliseconds 200
}

Write-Host "All done: attempted to grant 'pull' for team '$TeamName' (slug: $team_slug) on ${repos.Count} repositories."
