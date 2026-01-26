# Script PowerShell para instalar git hooks de sincronización automática

$REPO_DIR = Get-Location
$HOOKS_DIR = Join-Path $REPO_DIR ".git\hooks"

if (-not (Test-Path $HOOKS_DIR)) {
    Write-Host "❌ Error: .git\hooks no existe. Asegúrate de estar en la raíz del repositorio." -ForegroundColor Red
    exit 1
}

# Crear post-commit hook
$postCommitHook = @"
#!/bin/bash
# Git hook para sincronizar automáticamente después de cada commit

SYNC_SCRIPT="scripts/sync-to-subrepos.sh"

if [ -f "`$SYNC_SCRIPT" ]; then
    echo "🔄 Sincronizando cambios a subrepositorios..."
    bash "`$SYNC_SCRIPT" all
fi
"@

# Nota: En Windows, los hooks de git funcionan mejor con bash
# Si tienes Git Bash instalado, este hook funcionará
# Alternativamente, puedes crear un wrapper PowerShell

$postCommitPath = Join-Path $HOOKS_DIR "post-commit"
$postCommitHook | Out-File -FilePath $postCommitPath -Encoding ASCII -NoNewline

# Crear pre-push hook
$prePushHook = @"
#!/bin/bash
# Git hook para sincronizar automáticamente antes de hacer push

SYNC_SCRIPT="scripts/sync-to-subrepos.sh"

if [ -f "`$SYNC_SCRIPT" ]; then
    echo "🔄 Sincronizando cambios a subrepositorios antes de push..."
    bash "`$SYNC_SCRIPT" all
fi
"@

$prePushPath = Join-Path $HOOKS_DIR "pre-push"
$prePushHook | Out-File -FilePath $prePushPath -Encoding ASCII -NoNewline

Write-Host "✅ Git hooks instalados correctamente" -ForegroundColor Green
Write-Host "   - post-commit: Sincroniza después de cada commit"
Write-Host "   - pre-push: Sincroniza antes de cada push"
Write-Host ""
Write-Host "⚠️  Nota: Los hooks requieren Git Bash en Windows" -ForegroundColor Yellow
