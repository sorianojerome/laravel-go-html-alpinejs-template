<#
.SYNOPSIS
    Scaffold a new Laravel for Go (HTML Views + Tailwind CSS + Alpine.js) project.

.DESCRIPTION
    Creates a new project from the starter template repository, configures .env,
    updates go.laravel.com to the latest official release, generates APP_KEY,
    installs frontend dependencies, builds assets, and verifies the project.

.EXAMPLE
    .\scripts\new-laravel-go.ps1 my-new-app

.EXAMPLE
    .\scripts\new-laravel-go.ps1 my-new-app -UseGh -Visibility public
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [ValidateNotNullOrEmpty()]
    [string]$ProjectName,

    [Parameter()]
    [string]$TemplateRepo = 'sorianojerome/laravel-go-html-alpinejs-template',

    [Parameter()]
    [switch]$UseGh,

    [Parameter()]
    [ValidateSet('private', 'public')]
    [string]$Visibility = 'private',

    [Parameter()]
    [switch]$SkipUpdate
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Require-Command {
    param([string]$Name)
    if (-not (Get-Command $Name -ErrorAction SilentlyContinue)) {
        throw "Required command '$Name' was not found on PATH."
    }
}

function Invoke-Step {
    param(
        [string]$Label,
        [scriptblock]$Action
    )
    Write-Host "`n==> $Label" -ForegroundColor Cyan
    & $Action
    if ($LASTEXITCODE -ne 0) {
        throw "Step failed ($Label) with exit code $LASTEXITCODE."
    }
}

# Verify prerequisites
Require-Command 'git'
Require-Command 'go'
Require-Command 'npm'
if ($UseGh) {
    Require-Command 'gh'
}

if (Test-Path -LiteralPath $ProjectName) {
    throw "Target directory '$ProjectName' already exists."
}

$targetPath = Join-Path -Path (Get-Location).Path -ChildPath $ProjectName

# 1. Clone or create from GitHub template
if ($UseGh) {
    Invoke-Step "Creating GitHub repository '$ProjectName' from template '$TemplateRepo'" {
        gh repo create $ProjectName --template $TemplateRepo "--$Visibility" --clone
    }
} else {
    $repoUrl = if ($TemplateRepo -match '^(https?://|git@)') {
        $TemplateRepo
    } else {
        "https://github.com/$TemplateRepo.git"
    }

    Invoke-Step "Cloning starter template '$TemplateRepo' into '$ProjectName'" {
        git clone --depth=1 $repoUrl $ProjectName
    }

    Push-Location -LiteralPath $targetPath
    try {
        Remove-Item -Recurse -Force -LiteralPath '.git'
        Invoke-Step 'Initializing fresh Git repository' {
            git init
        }
    } finally {
        Pop-Location
    }
}

Push-Location -LiteralPath $targetPath
try {
    # Remove installer scripts from the scaffolded app if present
    $installerFiles = @(
        'scripts/new-laravel-go.ps1',
        'scripts/new-laravel-go.sh'
    )
    foreach ($file in $installerFiles) {
        if (Test-Path -LiteralPath $file) {
            Remove-Item -Force -LiteralPath $file
        }
    }
    if ((Test-Path -LiteralPath 'scripts') -and -not (Get-ChildItem -LiteralPath 'scripts' -Force)) {
        Remove-Item -LiteralPath 'scripts'
    }

    # 2. Configure .env
    Write-Host "`n==> Configuring .env" -ForegroundColor Cyan
    if (-not (Test-Path -LiteralPath '.env') -and (Test-Path -LiteralPath '.env.example')) {
        Copy-Item -LiteralPath '.env.example' -Destination '.env'
    }

    if (Test-Path -LiteralPath '.env') {
        $appNameValue = if ($ProjectName -match '\s') { "`"$ProjectName`"" } else { $ProjectName }
        $envContent = Get-Content -LiteralPath '.env' -Raw
        $envContent = [regex]::Replace($envContent, '(?m)^APP_NAME=.*$', "APP_NAME=$appNameValue")
        [System.IO.File]::WriteAllText((Join-Path $targetPath '.env'), $envContent, (New-Object System.Text.UTF8Encoding($false)))
    }

    # 3. Pull the latest official Laravel for Go release
    $oldVersion = (go list -m -f '{{.Version}}' go.laravel.com).Trim()
    $newVersion = $oldVersion

    if (-not $SkipUpdate) {
        Invoke-Step 'Updating go.laravel.com to latest release' {
            go get go.laravel.com@latest
        }
        Invoke-Step 'Tidying Go modules' {
            go mod tidy
        }
        $newVersion = (go list -m -f '{{.Version}}' go.laravel.com).Trim()
    } else {
        Write-Host "`n==> Skipping go.laravel.com update (-SkipUpdate)" -ForegroundColor Yellow
    }

    # Generate APP_KEY
    Invoke-Step 'Generating APP_KEY' {
        go run . key:generate
    }

    # 4. Install frontend dependencies & build assets
    Invoke-Step 'Installing npm dependencies' {
        npm install
    }
    Invoke-Step 'Building frontend assets' {
        npm run build
    }

    # 5. Verify the fresh project
    Write-Host "`n==> Running verification checks (go vet & go test)" -ForegroundColor Cyan
    $verificationFailed = $false

    go vet ./...
    if ($LASTEXITCODE -ne 0) {
        $verificationFailed = $true
    }

    if (-not $verificationFailed) {
        go test ./...
        if ($LASTEXITCODE -ne 0) {
            $verificationFailed = $true
        }
    }

    # 6. Summary & upgrade notice
    Write-Host "`n============================================================" -ForegroundColor Green
    Write-Host " Project created: $targetPath" -ForegroundColor Green
    Write-Host " go.laravel.com : $newVersion" -ForegroundColor Green
    Write-Host "============================================================" -ForegroundColor Green

    if ($oldVersion -ne $newVersion) {
        $docsDir = (go list -m -f '{{.Dir}}' go.laravel.com).Trim()
        Write-Host "`n[UPGRADE NOTICE]" -ForegroundColor Yellow
        Write-Host "go.laravel.com upgraded from $oldVersion to $newVersion." -ForegroundColor Yellow
        Write-Host "If any checks failed due to breaking changes, run the 'upgrading-laravel-go' skill" -ForegroundColor Yellow
        Write-Host "or review: $docsDir\docs\upgrade.md" -ForegroundColor Yellow
    }

    if ($verificationFailed) {
        Write-Host "`nVerification checks failed. Please review the errors above." -ForegroundColor Red
        exit 1
    }

    Write-Host "`nNext steps:" -ForegroundColor Cyan
    Write-Host "  cd $ProjectName"
    Write-Host "  # Update DATABASE_URL in .env if needed, then run:"
    Write-Host "  go run . migrate"
    Write-Host "  npm run dev"
} finally {
    Pop-Location
}
