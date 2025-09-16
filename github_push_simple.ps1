# EA Strategy Fox - Simple GitHub Push Script

Write-Host "🦊 EA Strategy Fox - GitHub Upload" -ForegroundColor Cyan
Write-Host "==================================" -ForegroundColor Cyan
Write-Host ""

# Check if we're in a Git repository
if (-not (Test-Path ".git")) {
    Write-Host "❌ Error: Not in a Git repository!" -ForegroundColor Red
    exit 1
}

# Check Git status
Write-Host "📊 Checking repository status..." -ForegroundColor Yellow
$gitStatus = git status --porcelain
if ($gitStatus) {
    Write-Host "⚠️  You have uncommitted changes:" -ForegroundColor Yellow
    git status --short
    Write-Host ""
}

# Check for existing remote
$existingRemote = git remote get-url origin 2>$null
if ($existingRemote) {
    Write-Host "📡 Remote origin: $existingRemote" -ForegroundColor Green
} else {
    Write-Host "🔗 No remote origin configured." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "First, create your GitHub repository:" -ForegroundColor Cyan
    Write-Host "1. Go to https://github.com/new" -ForegroundColor White
    Write-Host "2. Repository name: EA-Strategy-Fox" -ForegroundColor White
    Write-Host "3. Choose Public or Private" -ForegroundColor White
    Write-Host "4. Do NOT add README, .gitignore, or license" -ForegroundColor White
    Write-Host ""
    
    $repoUrl = Read-Host "Enter your GitHub repository URL"
    
    if (-not $repoUrl) {
        Write-Host "❌ No URL provided. Exiting." -ForegroundColor Red
        exit 1
    }
    
    Write-Host "🔗 Adding remote origin..." -ForegroundColor Yellow
    git remote add origin $repoUrl
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ Remote origin added!" -ForegroundColor Green
    } else {
        Write-Host "❌ Failed to add remote!" -ForegroundColor Red
        exit 1
    }
}

Write-Host ""

# Show current status
Write-Host "📡 Remote configuration:" -ForegroundColor Yellow
git remote -v

$currentBranch = git branch --show-current
Write-Host "📋 Current branch: $currentBranch" -ForegroundColor Cyan

$commitCount = git rev-list --count HEAD
Write-Host "📊 Commits to push: $commitCount" -ForegroundColor Cyan

$fileCount = (git ls-files).Count
Write-Host "📁 Files to upload: $fileCount" -ForegroundColor Cyan

Write-Host ""

# Ask for confirmation
$confirm = Read-Host "Push to GitHub now? (Y/n)"

if ($confirm -eq "n" -or $confirm -eq "N") {
    Write-Host "❌ Push cancelled." -ForegroundColor Yellow
    exit 0
}

# Push to GitHub
Write-Host ""
Write-Host "📤 Pushing to GitHub..." -ForegroundColor Yellow
Write-Host "This may take a few minutes..." -ForegroundColor White

git push -u origin $currentBranch

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "🎉 SUCCESS! Repository pushed to GitHub!" -ForegroundColor Green
    Write-Host ""
    Write-Host "📋 Next Steps:" -ForegroundColor Yellow
    Write-Host "1. Visit your repository on GitHub" -ForegroundColor White
    Write-Host "2. Verify all files are uploaded" -ForegroundColor White
    Write-Host "3. Configure repository settings" -ForegroundColor White
    Write-Host "4. Create your first release" -ForegroundColor White
    Write-Host ""
    Write-Host "🦊 Your EA Strategy Fox project is now live!" -ForegroundColor Cyan
} else {
    Write-Host ""
    Write-Host "❌ Push failed!" -ForegroundColor Red
    Write-Host "Try manually: git push -u origin $currentBranch" -ForegroundColor White
}

Write-Host ""
