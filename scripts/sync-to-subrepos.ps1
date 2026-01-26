# Script PowerShell para sincronizar cambios del repositorio padre a los subrepositorios
# Uso: .\scripts\sync-to-subrepos.ps1 [backend|backoffice|mobile|all]

param(
    [Parameter(Position=0)]
    [ValidateSet("backend", "backoffice", "mobile", "all")]
    [string]$Submodule = "all"
)

$ErrorActionPreference = "Stop"
$REPO_DIR = Get-Location
$SUBMODULES = @("backend", "backoffice", "mobile")
$GITHUB_USER = "Alexis910505"

function Sync-Submodule {
    param([string]$SubmoduleName)
    
    $submodulePath = Join-Path $REPO_DIR $SubmoduleName
    $remoteUrl = "https://github.com/$GITHUB_USER/beautystyle-$SubmoduleName.git"
    
    if (-not (Test-Path $submodulePath)) {
        Write-Host "⚠️  Carpeta $SubmoduleName no existe" -ForegroundColor Yellow
        return
    }
    
    Write-Host "🔄 Sincronizando $SubmoduleName..." -ForegroundColor Blue
    
    Push-Location $submodulePath
    
    try {
        # Verificar si es un repositorio git
        if (-not (Test-Path ".git")) {
            Write-Host "   Inicializando repositorio git en $SubmoduleName..." -ForegroundColor Blue
            git init
            git branch -M main
        }
        
        # Agregar remote si no existe
        $remotes = git remote
        if ($remotes -notcontains "origin") {
            Write-Host "   Agregando remote origin..." -ForegroundColor Blue
            git remote add origin $remoteUrl
        } else {
            git remote set-url origin $remoteUrl
        }
        
        # Agregar todos los cambios
        git add .
        
        # Verificar si hay cambios
        $status = git status --porcelain
        if ([string]::IsNullOrWhiteSpace($status)) {
            Write-Host "   ✓ $SubmoduleName : Sin cambios" -ForegroundColor Green
            return
        }
        
        # Commit
        git commit -m "sync: actualización desde repositorio padre" 2>&1 | Out-Null
        
        # Push
        Write-Host "   Subiendo cambios a $SubmoduleName..." -ForegroundColor Blue
        git push origin main 2>&1 | Out-Null
        
        Write-Host "   ✓ $SubmoduleName sincronizado" -ForegroundColor Green
    }
    catch {
        Write-Host "   ⚠️  Error: $_" -ForegroundColor Yellow
    }
    finally {
        Pop-Location
    }
}

# Procesar argumentos
if ($Submodule -eq "all") {
    Write-Host "🚀 Sincronizando todos los subrepositorios...`n" -ForegroundColor Blue
    foreach ($sub in $SUBMODULES) {
        Sync-Submodule -SubmoduleName $sub
        Write-Host ""
    }
} else {
    Sync-Submodule -SubmoduleName $Submodule
}

Write-Host "✅ Sincronización completada" -ForegroundColor Green
