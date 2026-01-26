#!/bin/bash

# Script para configurar los subrepositorios independientes
# Este script prepara cada carpeta como un repositorio independiente

set -e

REPO_DIR=$(pwd)
GITHUB_USER="Alexis910505"

# Colores
GREEN='\033[0;32m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
GRAY='\033[0;37m'
NC='\033[0m'

echo -e "${BLUE}🚀 Configurando subrepositorios independientes...${NC}\n"

setup_subrepo() {
    local name=$1
    local repo=$2
    local sub_path="$REPO_DIR/$name"
    local remote_url="https://github.com/$GITHUB_USER/$repo.git"
    
    if [ ! -d "$sub_path" ]; then
        echo -e "${YELLOW}⚠️  Carpeta $name no existe${NC}"
        return
    fi
    
    echo -e "${CYAN}📁 Configurando $name...${NC}"
    
    cd "$sub_path"
    
    # Verificar si ya es un repositorio git
    if [ ! -d ".git" ]; then
        echo -e "${GRAY}   Inicializando repositorio git...${NC}"
        git init
        git branch -M main
    else
        echo -e "${GRAY}   Repositorio git ya existe${NC}"
    fi
    
    # Verificar si ya tiene el remote correcto
    if git remote | grep -q "origin"; then
        current_url=$(git remote get-url origin)
        if [ "$current_url" != "$remote_url" ]; then
            echo -e "${GRAY}   Actualizando remote origin...${NC}"
            git remote set-url origin "$remote_url"
        else
            echo -e "${GRAY}   Remote origin ya está configurado correctamente${NC}"
        fi
    else
        echo -e "${GRAY}   Agregando remote origin...${NC}"
        git remote add origin "$remote_url"
    fi
    
    # Verificar si hay cambios sin commitear
    if ! git diff --quiet || ! git diff --cached --quiet; then
        echo -e "${GRAY}   Agregando cambios...${NC}"
        git add .
        git commit -m "Initial commit: $name" || true
    fi
    
    # Verificar si el repositorio remoto existe
    echo -e "${GRAY}   Verificando repositorio remoto...${NC}"
    if git ls-remote --heads origin main &>/dev/null; then
        echo -e "${GREEN}   ✓ Repositorio remoto existe${NC}"
        # Intentar hacer push
        echo -e "${GRAY}   Subiendo cambios al repositorio remoto...${NC}"
        if git push -u origin main 2>/dev/null; then
            echo -e "${GREEN}   ✓ Cambios subidos correctamente${NC}"
        else
            echo -e "${YELLOW}   ⚠️  Error al subir cambios (puede que el repo esté vacío)${NC}"
            echo -e "${YELLOW}      Intenta manualmente: git push -u origin main${NC}"
        fi
    else
        echo -e "${YELLOW}   ⚠️  Repositorio remoto no existe aún${NC}"
        echo -e "${YELLOW}      Crea el repositorio en GitHub: $repo${NC}"
        echo -e "${YELLOW}      URL: $remote_url${NC}"
        echo -e "${YELLOW}      Luego ejecuta: git push -u origin main${NC}"
    fi
    
    echo -e "${GREEN}   ✅ $name configurado${NC}\n"
    cd "$REPO_DIR"
}

# Configurar cada subrepositorio
setup_subrepo "backend" "beautystyle-backend"
setup_subrepo "backoffice" "beautystyle-backoffice"
setup_subrepo "mobile" "beautystyle-mobile"

echo -e "${BLUE}📋 Resumen:${NC}"
echo -e "1. Si algún repositorio no existe en GitHub, créalo primero"
echo -e "2. Luego ejecuta este script nuevamente para hacer push"
echo -e "3. O ejecuta manualmente: git push -u origin main en cada carpeta"
echo -e "\n${GREEN}✅ Configuración completada${NC}"
