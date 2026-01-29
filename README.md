# GitHub Team Repository Access Granter

A PowerShell script that automates granting read ("pull") access to a GitHub team across all repositories in an organization.

## Overview

This tool is useful for GitHub Classroom administrators and organization managers who need to quickly grant a team read-only access to all repositories without manually configuring each one. It uses the GitHub REST API to:

1. Find the specified team within your organization
2. Iterate through all repositories in the organization
3. Grant the team "pull" (read-only) access to each repository

## Prerequisites

- **PowerShell 7+** recommended (though it works with Windows PowerShell 5.1+)
- **GitHub Personal Access Token (PAT)** with the following scopes:
  - `admin:org` - To manage organization teams and repositories
  - `repo` - To access and manage repositories
- **Organization Owner** access (the PAT must be owned by an org owner)
- If your organization uses **SAML/SSO**, the PAT owner must be SSO-authorized

## Quick Start

### 1. Create a Personal Access Token

1. Go to GitHub Settings → Developer settings → [Personal access tokens](https://github.com/settings/tokens)
2. Click "Generate new token" (Classic)
3. Select scopes: `admin:org` and `repo`
4. Click "Generate token" and copy it immediately

### 2. Copy the Script to Your Working Folder

⚠️ **Important**: Do NOT configure the script in this repository. Instead:

1. Clone or download this repository
2. **Copy `grant.ps1` to a separate folder** on your computer (outside the repo)
3. Edit that copy with your own values

This ensures you never accidentally push your token back to GitHub.

### 3. Edit with Your Configuration

In your copied `grant.ps1`, update these variables:

```powershell
$Org = "your-org-name"           # Your GitHub organization slug
$Token = "your-github-token"     # The PAT you created above
$TeamName = "your-team-name"     # The exact name of the team in your org
```

### 4. Run the Script

```powershell
.\grant.ps1
```

The script will find your team, list all repositories, and grant them read-only access.

## Security Reminder

- **Never edit `grant.ps1` in the cloned repository** — always use a copy in a separate working folder
- **Never commit your token to version control**


## License

Feel free to use and modify as needed for your GitHub organization.
