#!/bin/bash

# Script para sincronizar cambios desde los subrepositorios al repositorio padre
# Uso: ./scripts/sync-from-subrepos.sh [backend|backoffice|mobile|all]

set -e

REPO_DIR=$(pwd)
SUBMODULES=("backend" "backoffice" "mobile")

# Colores para output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

sync_from_submodule() {
    local submodule=$1
    local submodule_path="$REPO_DIR/$submodule"
    
    if [ ! -d "$submodule_path" ]; then
        echo -e "${YELLOW}⚠️  Carpeta $submodule no existe${NC}"
        return
    fi
    
    echo -e "${BLUE}🔄 Sincronizando desde $submodule...${NC}"
    
    cd "$submodule_path"
    
    # Verificar si es un repositorio git
    if [ ! -d ".git" ]; then
        echo -e "${YELLOW}   ⚠️  $submodule no es un repositorio git${NC}"
        cd "$REPO_DIR"
        return
    fi
    
    # Pull de cambios remotos
    echo -e "${BLUE}   Obteniendo cambios remotos...${NC}"
    git pull origin main || echo "   No hay cambios remotos"
    
    cd "$REPO_DIR"
    
    # Agregar cambios al repositorio padre
    git add "$submodule"
    
    # Verificar si hay cambios
    if git diff --staged --quiet; then
        echo -e "${GREEN}   ✓ $submodule: Sin cambios nuevos${NC}"
        return
    fi
    
    # Commit en el repositorio padre
    git commit -m "sync: actualización desde $submodule" || echo "   Sin cambios nuevos"
    
    echo -e "${GREEN}   ✓ $submodule sincronizado al padre${NC}"
}

# Procesar argumentos
if [ "$1" = "all" ] || [ -z "$1" ]; then
    echo -e "${BLUE}🚀 Sincronizando desde todos los subrepositorios...${NC}\n"
    for submodule in "${SUBMODULES[@]}"; do
        sync_from_submodule "$submodule"
        echo ""
    done
elif [ "$1" = "backend" ] || [ "$1" = "backoffice" ] || [ "$1" = "mobile" ]; then
    sync_from_submodule "$1"
else
    echo "Uso: $0 [backend|backoffice|mobile|all]"
    exit 1
fi

echo -e "${GREEN}✅ Sincronización completada${NC}"
