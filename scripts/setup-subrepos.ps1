# Script para configurar los subrepositorios independientes
# Este script prepara cada carpeta como un repositorio independiente

$ErrorActionPreference = "Stop"
$REPO_DIR = Get-Location
$GITHUB_USER = "Alexis910505"

$SUBMODULES = @(
    @{Name="backend"; Repo="beautystyle-backend"},
    @{Name="backoffice"; Repo="beautystyle-backoffice"},
    @{Name="mobile"; Repo="beautystyle-mobile"}
)

Write-Host "🚀 Configurando subrepositorios independientes...`n" -ForegroundColor Blue

foreach ($sub in $SUBMODULES) {
    $subPath = Join-Path $REPO_DIR $sub.Name
    $remoteUrl = "https://github.com/$GITHUB_USER/$($sub.Repo).git"
    
    if (-not (Test-Path $subPath)) {
        Write-Host "⚠️  Carpeta $($sub.Name) no existe" -ForegroundColor Yellow
        continue
    }
    
    Write-Host "📁 Configurando $($sub.Name)..." -ForegroundColor Cyan
    
    Push-Location $subPath
    
    try {
        # Verificar si ya es un repositorio git
        if (-not (Test-Path ".git")) {
            Write-Host "   Inicializando repositorio git..." -ForegroundColor Gray
            git init
            git branch -M main
        } else {
            Write-Host "   Repositorio git ya existe" -ForegroundColor Gray
        }
        
        # Verificar si ya tiene el remote correcto
        $remotes = git remote
        if ($remotes -contains "origin") {
            $currentUrl = git remote get-url origin
            if ($currentUrl -ne $remoteUrl) {
                Write-Host "   Actualizando remote origin..." -ForegroundColor Gray
                git remote set-url origin $remoteUrl
            } else {
                Write-Host "   Remote origin ya está configurado correctamente" -ForegroundColor Gray
            }
        } else {
            Write-Host "   Agregando remote origin..." -ForegroundColor Gray
            git remote add origin $remoteUrl
        }
        
        # Verificar si hay cambios sin commitear
        $status = git status --porcelain
        if (-not [string]::IsNullOrWhiteSpace($status)) {
            Write-Host "   Agregando cambios..." -ForegroundColor Gray
            git add .
            git commit -m "Initial commit: $($sub.Name)" 2>&1 | Out-Null
        }
        
        # Verificar si el repositorio remoto existe
        Write-Host "   Verificando repositorio remoto..." -ForegroundColor Gray
        $remoteExists = $false
        try {
            git ls-remote --heads origin main 2>&1 | Out-Null
            if ($LASTEXITCODE -eq 0) {
                $remoteExists = $true
                Write-Host "   ✓ Repositorio remoto existe" -ForegroundColor Green
            }
        } catch {
            $remoteExists = $false
        }
        
        if (-not $remoteExists) {
            Write-Host "   ⚠️  Repositorio remoto no existe aún" -ForegroundColor Yellow
            Write-Host "      Crea el repositorio en GitHub: $($sub.Repo)" -ForegroundColor Yellow
            Write-Host "      URL: $remoteUrl" -ForegroundColor Yellow
            Write-Host "      Luego ejecuta: git push -u origin main" -ForegroundColor Yellow
        } else {
            # Intentar hacer push
            Write-Host "   Subiendo cambios al repositorio remoto..." -ForegroundColor Gray
            try {
                git push -u origin main 2>&1 | Out-Null
                Write-Host "   ✓ Cambios subidos correctamente" -ForegroundColor Green
            } catch {
                Write-Host "   ⚠️  Error al subir cambios (puede que el repo esté vacío)" -ForegroundColor Yellow
                Write-Host "      Intenta manualmente: git push -u origin main" -ForegroundColor Yellow
            }
        }
        
        Write-Host "   ✅ $($sub.Name) configurado`n" -ForegroundColor Green
    }
    catch {
        Write-Host "   ❌ Error: $_" -ForegroundColor Red
    }
    finally {
        Pop-Location
    }
}

Write-Host "`n📋 Resumen:" -ForegroundColor Blue
Write-Host "1. Si algún repositorio no existe en GitHub, créalo primero" -ForegroundColor White
Write-Host "2. Luego ejecuta este script nuevamente para hacer push" -ForegroundColor White
Write-Host "3. O ejecuta manualmente: git push -u origin main en cada carpeta" -ForegroundColor White
Write-Host "`n✅ Configuración completada" -ForegroundColor Green
