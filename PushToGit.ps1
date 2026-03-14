# PushToGit.ps1 - Pushes MyProject2 to GitHub
# Run from project root: .\PushToGit.ps1
# Or with repo URL: .\PushToGit.ps1 -RepoUrl "https://github.com/YOUR_USERNAME/MyProject2.git"

param(
    [string]$RepoUrl = "",
    [string]$CommitMessage = "Initial commit - MyProject2 baseline"
)

$ErrorActionPreference = "Stop"
$ProjectRoot = $PSScriptRoot

Write-Host "=== MyProject2 Git Push Tool ===" -ForegroundColor Cyan
Write-Host ""

# Ensure we're in project root
Set-Location $ProjectRoot

# Step 1: Check if .git exists
if (-not (Test-Path ".git")) {
    Write-Host "Initializing Git repository..." -ForegroundColor Yellow
    git init
    git lfs install
    Write-Host "Done." -ForegroundColor Green
    Write-Host ""
}

# Step 2: Remove stale lock if present
$lockPath = ".git\index.lock"
if (Test-Path $lockPath) {
    Write-Host "Removing stale Git lock file..." -ForegroundColor Yellow
    Remove-Item $lockPath -Force -ErrorAction SilentlyContinue
    Start-Sleep -Seconds 1
    Write-Host ""
}

# Step 3: Stage all files
Write-Host "Staging files (this may take a few minutes for large Content folders)..." -ForegroundColor Yellow
git add .
Write-Host "Done." -ForegroundColor Green
Write-Host ""

# Step 4: Check if there's anything to commit
$status = git status --porcelain
if ([string]::IsNullOrWhiteSpace($status)) {
    Write-Host "Nothing to commit - working tree is clean." -ForegroundColor Green
} else {
    Write-Host "Creating commit..." -ForegroundColor Yellow
    git commit -m $CommitMessage
    Write-Host "Commit created." -ForegroundColor Green
    Write-Host ""
}

# Step 5: Push to GitHub (if URL provided)
if ($RepoUrl) {
    $remoteExists = git remote get-url origin 2>$null
    if (-not $remoteExists) {
        Write-Host "Adding remote origin..." -ForegroundColor Yellow
        git remote add origin $RepoUrl
    } else {
        Write-Host "Remote origin already set." -ForegroundColor Green
    }
    
    Write-Host "Pushing to GitHub (this may take a while with LFS assets)..." -ForegroundColor Yellow
    git branch -M main
    git push -u origin main
    Write-Host ""
    Write-Host "Success! Your project is now on GitHub." -ForegroundColor Green
} else {
    Write-Host "=== Local steps complete ===" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "To push to GitHub:" -ForegroundColor Yellow
    Write-Host "1. Create a new repo at https://github.com/new (don't add README)" -ForegroundColor White
    Write-Host "2. Run this script again with your repo URL:" -ForegroundColor White
    Write-Host "   .\PushToGit.ps1 -RepoUrl 'https://github.com/YOUR_USERNAME/MyProject2.git'" -ForegroundColor White
    Write-Host ""
    Write-Host "Or run manually:" -ForegroundColor Yellow
    Write-Host "   git remote add origin https://github.com/YOUR_USERNAME/MyProject2.git" -ForegroundColor White
    Write-Host "   git branch -M main" -ForegroundColor White
    Write-Host "   git push -u origin main" -ForegroundColor White
}
