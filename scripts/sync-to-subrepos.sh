#!/bin/bash

# Script para sincronizar cambios del repositorio padre a los subrepositorios
# Uso: ./scripts/sync-to-subrepos.sh [backend|backoffice|mobile|all]

set -e

REPO_DIR=$(pwd)
SUBMODULES=("backend" "backoffice" "mobile")
GITHUB_USER="Alexis910505"

# Colores para output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

sync_submodule() {
    local submodule=$1
    local submodule_path="$REPO_DIR/$submodule"
    local remote_url="https://github.com/$GITHUB_USER/beautystyle-$submodule.git"
    
    if [ ! -d "$submodule_path" ]; then
        echo -e "${YELLOW}⚠️  Carpeta $submodule no existe${NC}"
        return
    fi
    
    echo -e "${BLUE}🔄 Sincronizando $submodule...${NC}"
    
    cd "$submodule_path"
    
    # Verificar si es un repositorio git
    if [ ! -d ".git" ]; then
        echo -e "${BLUE}   Inicializando repositorio git en $submodule...${NC}"
        git init
        git branch -M main
    fi
    
    # Agregar remote si no existe
    if ! git remote | grep -q "origin"; then
        echo -e "${BLUE}   Agregando remote origin...${NC}"
        git remote add origin "$remote_url" 2>/dev/null || git remote set-url origin "$remote_url"
    fi
    
    # Agregar todos los cambios
    git add .
    
    # Verificar si hay cambios
    if git diff --staged --quiet && git diff --quiet; then
        echo -e "${GREEN}   ✓ $submodule: Sin cambios${NC}"
        cd "$REPO_DIR"
        return
    fi
    
    # Commit
    git commit -m "sync: actualización desde repositorio padre" || echo "   Sin cambios nuevos"
    
    # Push
    echo -e "${BLUE}   Subiendo cambios a $submodule...${NC}"
    git push origin main || git push origin main --force
    
    echo -e "${GREEN}   ✓ $submodule sincronizado${NC}"
    cd "$REPO_DIR"
}

# Procesar argumentos
if [ "$1" = "all" ] || [ -z "$1" ]; then
    echo -e "${BLUE}🚀 Sincronizando todos los subrepositorios...${NC}\n"
    for submodule in "${SUBMODULES[@]}"; do
        sync_submodule "$submodule"
        echo ""
    done
elif [ "$1" = "backend" ] || [ "$1" = "backoffice" ] || [ "$1" = "mobile" ]; then
    sync_submodule "$1"
else
    echo "Uso: $0 [backend|backoffice|mobile|all]"
    exit 1
fi

echo -e "${GREEN}✅ Sincronización completada${NC}"
