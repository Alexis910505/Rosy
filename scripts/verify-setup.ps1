# Script para verificar que los subrepositorios y el padre están configurados correctamente

$ErrorActionPreference = "Continue"
$REPO_DIR = Get-Location
$GITHUB_USER = "Alexis910505"

$SUBMODULES = @(
    @{Name="backend"; Repo="beautystyle-backend"},
    @{Name="backoffice"; Repo="beautystyle-backoffice"},
    @{Name="mobile"; Repo="beautystyle-mobile"}
)

$allGood = $true

Write-Host "🔍 Verificando configuración de repositorios...`n" -ForegroundColor Blue

# Verificar repositorio padre
Write-Host "📁 REPOSITORIO PADRE" -ForegroundColor Cyan
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Gray

$parentRemote = git remote get-url origin 2>&1
if ($parentRemote -like "*beautystyle.git") {
    Write-Host "✅ Remote configurado correctamente: $parentRemote" -ForegroundColor Green
} else {
    Write-Host "❌ Remote incorrecto: $parentRemote" -ForegroundColor Red
    Write-Host "   Esperado: https://github.com/$GITHUB_USER/beautystyle.git" -ForegroundColor Yellow
    $allGood = $false
}

$parentBranch = git branch --show-current
if ($parentBranch -eq "main") {
    Write-Host "✅ Rama actual: $parentBranch" -ForegroundColor Green
} else {
    Write-Host "⚠️  Rama actual: $parentBranch (debería ser 'main')" -ForegroundColor Yellow
}

$parentStatus = git status --porcelain
if ([string]::IsNullOrWhiteSpace($parentStatus)) {
    Write-Host "✅ Repositorio padre limpio (sin cambios sin commitear)" -ForegroundColor Green
} else {
    Write-Host "⚠️  Hay cambios sin commitear en el repositorio padre" -ForegroundColor Yellow
}

Write-Host ""

# Verificar cada subrepositorio
foreach ($sub in $SUBMODULES) {
    $subPath = Join-Path $REPO_DIR $sub.Name
    $expectedRemote = "https://github.com/$GITHUB_USER/$($sub.Repo).git"
    
    Write-Host "📁 SUBREPOSITORIO: $($sub.Name)" -ForegroundColor Cyan
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Gray
    
    if (-not (Test-Path $subPath)) {
        Write-Host "❌ Carpeta no existe: $subPath" -ForegroundColor Red
        $allGood = $false
        Write-Host ""
        continue
    }
    
    Push-Location $subPath
    
    # Verificar si es un repositorio git
    if (-not (Test-Path ".git")) {
        Write-Host "❌ No es un repositorio git" -ForegroundColor Red
        $allGood = $false
    } else {
        Write-Host "✅ Es un repositorio git" -ForegroundColor Green
        
        # Verificar remote
        $subRemote = git remote get-url origin 2>&1
        if ($subRemote -eq $expectedRemote) {
            Write-Host "✅ Remote configurado correctamente: $subRemote" -ForegroundColor Green
        } else {
            Write-Host "❌ Remote incorrecto: $subRemote" -ForegroundColor Red
            Write-Host "   Esperado: $expectedRemote" -ForegroundColor Yellow
            $allGood = $false
        }
        
        # Verificar rama
        $subBranch = git branch --show-current
        if ($subBranch -eq "main") {
            Write-Host "✅ Rama actual: $subBranch" -ForegroundColor Green
        } else {
            Write-Host "⚠️  Rama actual: $subBranch (debería ser 'main')" -ForegroundColor Yellow
        }
        
        # Verificar si el repositorio remoto existe
        Write-Host "   Verificando repositorio remoto..." -ForegroundColor Gray
        $null = git ls-remote --heads origin main 2>&1
        if ($LASTEXITCODE -eq 0) {
            Write-Host "✅ Repositorio remoto existe y es accesible" -ForegroundColor Green
            
            # Verificar si hay commits
            $remoteCommits = git ls-remote --heads origin main 2>&1
            if ($remoteCommits -match "refs/heads/main") {
                Write-Host "✅ Repositorio remoto tiene commits" -ForegroundColor Green
            } else {
                Write-Host "⚠️  Repositorio remoto existe pero está vacío" -ForegroundColor Yellow
                Write-Host "   Ejecuta: git push -u origin main" -ForegroundColor Yellow
            }
        } else {
            Write-Host "❌ Repositorio remoto no existe o no es accesible" -ForegroundColor Red
            Write-Host "   Crea el repositorio en GitHub: $($sub.Repo)" -ForegroundColor Yellow
            $allGood = $false
        }
        
        # Verificar estado
        $subStatus = git status --porcelain
        if ([string]::IsNullOrWhiteSpace($subStatus)) {
            Write-Host "✅ Repositorio limpio (sin cambios sin commitear)" -ForegroundColor Green
        } else {
            Write-Host "⚠️  Hay cambios sin commitear" -ForegroundColor Yellow
        }
        
        # Verificar sincronización con el padre
        Write-Host "   Verificando sincronización con padre..." -ForegroundColor Gray
        $files = Get-ChildItem -Path (Join-Path $REPO_DIR $sub.Name) -Recurse -File -ErrorAction SilentlyContinue
        $fileCount = ($files | Where-Object { 
            $_.FullName -notlike "*\.git*" -and 
            $_.FullName -notlike "*node_modules*" -and 
            $_.FullName -notlike "*\.dart_tool*" 
        }).Count
        
        if ($fileCount -gt 0) {
            Write-Host "✅ Carpeta tiene $fileCount archivos (sincronizado con padre)" -ForegroundColor Green
        } else {
            Write-Host "⚠️  Carpeta parece estar vacía" -ForegroundColor Yellow
        }
    }
    
    Pop-Location
    Write-Host ""
}

# Verificar scripts de sincronización
Write-Host "📜 SCRIPTS DE SINCRONIZACIÓN" -ForegroundColor Cyan
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Gray

$scripts = @(
    "sync-to-subrepos.ps1",
    "sync-to-subrepos.sh",
    "sync-from-subrepos.ps1",
    "sync-from-subrepos.sh",
    "setup-subrepos.ps1",
    "setup-subrepos.sh"
)

foreach ($script in $scripts) {
    $scriptPath = Join-Path $REPO_DIR "scripts\$script"
    if (Test-Path $scriptPath) {
        Write-Host "✅ $script existe" -ForegroundColor Green
    } else {
        Write-Host "❌ $script no existe" -ForegroundColor Red
        $allGood = $false
    }
}

Write-Host ""

# Resumen final
Write-Host "📊 RESUMEN" -ForegroundColor Cyan
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Gray

if ($allGood) {
    Write-Host "✅ Todo está configurado correctamente!" -ForegroundColor Green
    Write-Host ""
    Write-Host "🎉 Puedes usar los scripts de sincronización:" -ForegroundColor Blue
    Write-Host "   .\scripts\sync-to-subrepos.ps1 all" -ForegroundColor White
    Write-Host "   .\scripts\sync-from-subrepos.ps1 all" -ForegroundColor White
} else {
    Write-Host "⚠️  Hay algunos problemas que necesitan atención" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Revisa los errores arriba y:" -ForegroundColor White
    Write-Host "1. Crea los repositorios faltantes en GitHub" -ForegroundColor White
    Write-Host "2. Configura los remotes correctamente" -ForegroundColor White
    Write-Host "3. Ejecuta: .\scripts\setup-subrepos.ps1" -ForegroundColor White
}

Write-Host ""
