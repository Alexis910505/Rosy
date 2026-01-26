# Script PowerShell para sincronizar cambios desde los subrepositorios al repositorio padre
# Uso: .\scripts\sync-from-subrepos.ps1 [backend|backoffice|mobile|all]

param(
    [Parameter(Position=0)]
    [ValidateSet("backend", "backoffice", "mobile", "all")]
    [string]$Submodule = "all"
)

$ErrorActionPreference = "Stop"
$REPO_DIR = Get-Location
$SUBMODULES = @("backend", "backoffice", "mobile")

function Sync-FromSubmodule {
    param([string]$SubmoduleName)
    
    $submodulePath = Join-Path $REPO_DIR $SubmoduleName
    
    if (-not (Test-Path $submodulePath)) {
        Write-Host "⚠️  Carpeta $SubmoduleName no existe" -ForegroundColor Yellow
        return
    }
    
    Write-Host "🔄 Sincronizando desde $SubmoduleName..." -ForegroundColor Blue
    
    Push-Location $submodulePath
    
    try {
        # Verificar si es un repositorio git
        if (-not (Test-Path ".git")) {
            Write-Host "   ⚠️  $SubmoduleName no es un repositorio git" -ForegroundColor Yellow
            return
        }
        
        # Pull de cambios remotos
        Write-Host "   Obteniendo cambios remotos..." -ForegroundColor Blue
        git pull origin main 2>&1 | Out-Null
    }
    catch {
        Write-Host "   ⚠️  No hay cambios remotos o error: $_" -ForegroundColor Yellow
    }
    finally {
        Pop-Location
    }
    
    # Agregar cambios al repositorio padre
    Push-Location $REPO_DIR
    try {
        git add $SubmoduleName
        
        # Verificar si hay cambios
        $status = git status --porcelain $SubmoduleName
        if ([string]::IsNullOrWhiteSpace($status)) {
            Write-Host "   ✓ $SubmoduleName : Sin cambios nuevos" -ForegroundColor Green
            return
        }
        
        # Commit en el repositorio padre
        git commit -m "sync: actualización desde $SubmoduleName" 2>&1 | Out-Null
        
        Write-Host "   ✓ $SubmoduleName sincronizado al padre" -ForegroundColor Green
    }
    finally {
        Pop-Location
    }
}

# Procesar argumentos
if ($Submodule -eq "all") {
    Write-Host "🚀 Sincronizando desde todos los subrepositorios...`n" -ForegroundColor Blue
    foreach ($sub in $SUBMODULES) {
        Sync-FromSubmodule -SubmoduleName $sub
        Write-Host ""
    }
} else {
    Sync-FromSubmodule -SubmoduleName $Submodule
}

Write-Host "✅ Sincronización completada" -ForegroundColor Green
