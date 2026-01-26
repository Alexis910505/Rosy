#!/bin/bash

# Script para instalar git hooks de sincronización automática

REPO_DIR=$(pwd)
HOOKS_DIR="$REPO_DIR/.git/hooks"

if [ ! -d "$HOOKS_DIR" ]; then
    echo "❌ Error: .git/hooks no existe. Asegúrate de estar en la raíz del repositorio."
    exit 1
fi

# Crear post-commit hook
cat > "$HOOKS_DIR/post-commit" << 'EOF'
#!/bin/bash
# Git hook para sincronizar automáticamente después de cada commit

SYNC_SCRIPT="scripts/sync-to-subrepos.sh"

if [ -f "$SYNC_SCRIPT" ]; then
    echo "🔄 Sincronizando cambios a subrepositorios..."
    bash "$SYNC_SCRIPT" all
fi
EOF

# Crear pre-push hook
cat > "$HOOKS_DIR/pre-push" << 'EOF'
#!/bin/bash
# Git hook para sincronizar automáticamente antes de hacer push

SYNC_SCRIPT="scripts/sync-to-subrepos.sh"

if [ -f "$SYNC_SCRIPT" ]; then
    echo "🔄 Sincronizando cambios a subrepositorios antes de push..."
    bash "$SYNC_SCRIPT" all
fi
EOF

# Dar permisos de ejecución
chmod +x "$HOOKS_DIR/post-commit"
chmod +x "$HOOKS_DIR/pre-push"

echo "✅ Git hooks instalados correctamente"
echo "   - post-commit: Sincroniza después de cada commit"
echo "   - pre-push: Sincroniza antes de cada push"
