# EA Strategy Fox - GitHub Push Script
# This script helps you push your repository to GitHub

Write-Host "🦊 EA Strategy Fox - GitHub Upload Script" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""

# Check if we're in a Git repository
if (-not (Test-Path ".git")) {
    Write-Host "❌ Error: Not in a Git repository!" -ForegroundColor Red
    Write-Host "Please run this script from the EA Strategy Fox project directory." -ForegroundColor Yellow
    exit 1
}

# Check current Git status
Write-Host "📊 Checking repository status..." -ForegroundColor Yellow
$gitStatus = git status --porcelain
if ($gitStatus) {
    Write-Host "⚠️  Warning: You have uncommitted changes:" -ForegroundColor Yellow
    git status --short
    Write-Host ""
    $continue = Read-Host "Do you want to continue anyway? (y/N)"
    if ($continue -ne "y" -and $continue -ne "Y") {
        Write-Host "❌ Aborted by user." -ForegroundColor Red
        exit 1
    }
} else {
    Write-Host "✅ Repository is clean - all changes committed." -ForegroundColor Green
}

Write-Host ""

# Check if remote origin already exists
$existingRemote = git remote get-url origin 2>$null
if ($existingRemote) {
    Write-Host "📡 Remote origin already configured: $existingRemote" -ForegroundColor Green
    $useExisting = Read-Host "Use existing remote? (Y/n)"
    if ($useExisting -eq "n" -or $useExisting -eq "N") {
        $newUrl = Read-Host "Enter new GitHub repository URL"
        if ($newUrl) {
            git remote set-url origin $newUrl
            Write-Host "✅ Remote origin updated to: $newUrl" -ForegroundColor Green
        }
    }
} else {
    Write-Host "🔗 No remote origin configured." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Please create your GitHub repository first:" -ForegroundColor Cyan
    Write-Host "1. Go to https://github.com/new" -ForegroundColor White
    Write-Host "2. Repository name: EA-Strategy-Fox" -ForegroundColor White
    Write-Host "3. Description: Professional-grade Expert Advisor for MetaTrader 5..." -ForegroundColor White
    Write-Host "4. Choose Public or Private" -ForegroundColor White
    Write-Host "5. Do NOT add README, .gitignore, or license (we have these)" -ForegroundColor White
    Write-Host "6. Click 'Create repository'" -ForegroundColor White
    Write-Host ""
    
    $repoUrl = Read-Host "Enter your GitHub repository URL (e.g., https://github.com/yourusername/EA-Strategy-Fox.git)"
    
    if (-not $repoUrl) {
        Write-Host "❌ No repository URL provided. Exiting." -ForegroundColor Red
        exit 1
    }
    
    # Validate URL format
    if ($repoUrl -notmatch "^https://github\.com/.+/.+\.git$") {
        Write-Host "⚠️  Warning: URL format doesn't look like a GitHub repository URL." -ForegroundColor Yellow
        $continue = Read-Host "Continue anyway? (y/N)"
        if ($continue -ne "y" -and $continue -ne "Y") {
            Write-Host "❌ Aborted by user." -ForegroundColor Red
            exit 1
        }
    }
    
    # Add remote origin
    Write-Host "🔗 Adding remote origin..." -ForegroundColor Yellow
    git remote add origin $repoUrl
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ Remote origin added successfully!" -ForegroundColor Green
    } else {
        Write-Host "❌ Failed to add remote origin!" -ForegroundColor Red
        exit 1
    }
}

Write-Host ""

# Show current remote configuration
Write-Host "📡 Current remote configuration:" -ForegroundColor Yellow
git remote -v

Write-Host ""

# Ask about branch name preference
$currentBranch = git branch --show-current
Write-Host "📋 Current branch: $currentBranch" -ForegroundColor Cyan

if ($currentBranch -eq "master") {
    $useMain = Read-Host "Rename branch to 'main' (GitHub default)? (Y/n)"
    if ($useMain -ne "n" -and $useMain -ne "N") {
        Write-Host "🔄 Renaming branch to 'main'..." -ForegroundColor Yellow
        git branch -M main
        $currentBranch = "main"
        Write-Host "✅ Branch renamed to 'main'" -ForegroundColor Green
    }
}

Write-Host ""

# Final confirmation
Write-Host "🚀 Ready to push to GitHub!" -ForegroundColor Green
Write-Host "Repository: $(git remote get-url origin)" -ForegroundColor Cyan
Write-Host "Branch: $currentBranch" -ForegroundColor Cyan

# Count commits
$commitCount = git rev-list --count HEAD
Write-Host "Commits to push: $commitCount" -ForegroundColor Cyan

# Count files
$fileCount = (git ls-files).Count
Write-Host "Files to upload: $fileCount" -ForegroundColor Cyan

Write-Host ""
$confirm = Read-Host "Push to GitHub now? (Y/n)"

if ($confirm -eq "n" -or $confirm -eq "N") {
    Write-Host "❌ Push cancelled by user." -ForegroundColor Yellow
    Write-Host "You can push manually later with: git push -u origin $currentBranch" -ForegroundColor White
    exit 0
}

# Push to GitHub
Write-Host ""
Write-Host "📤 Pushing to GitHub..." -ForegroundColor Yellow
Write-Host "This may take a few minutes for the first push..." -ForegroundColor White

git push -u origin $currentBranch

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "🎉 SUCCESS! Repository pushed to GitHub!" -ForegroundColor Green
    Write-Host ""
    Write-Host "📋 Next Steps:" -ForegroundColor Yellow
    Write-Host "1. Visit your repository: $(git remote get-url origin -replace '\.git$', '')" -ForegroundColor White
    Write-Host "2. Verify all files are uploaded correctly" -ForegroundColor White
    Write-Host "3. Configure repository settings (Issues, Discussions, etc.)" -ForegroundColor White
    Write-Host "4. Create your first release (v2.0.0)" -ForegroundColor White
    Write-Host "5. Add repository topics and description" -ForegroundColor White
    Write-Host ""
    Write-Host "🦊 Your EA Strategy Fox project is now live on GitHub!" -ForegroundColor Cyan
} else {
    Write-Host ""
    Write-Host "❌ Push failed!" -ForegroundColor Red
    Write-Host "Common issues:" -ForegroundColor Yellow
    Write-Host "- Check your GitHub credentials" -ForegroundColor White
    Write-Host "- Verify repository URL is correct" -ForegroundColor White
    Write-Host "- Ensure you have push permissions" -ForegroundColor White
    Write-Host ""
    Write-Host "You can try pushing manually with:" -ForegroundColor White
    Write-Host "git push -u origin $currentBranch" -ForegroundColor Cyan
    exit 1
}

Write-Host ""
Write-Host "🎊 Repository upload complete!" -ForegroundColor Green
