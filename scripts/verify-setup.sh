#!/bin/bash

# Script para verificar que los subrepositorios y el padre están configurados correctamente

set -e

REPO_DIR=$(pwd)
GITHUB_USER="Alexis910505"

# Colores
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
GRAY='\033[0;37m'
NC='\033[0m'

SUBMODULES=(
    "backend:beautystyle-backend"
    "backoffice:beautystyle-backoffice"
    "mobile:beautystyle-mobile"
)

all_good=true

echo -e "${BLUE}🔍 Verificando configuración de repositorios...${NC}\n"

# Verificar repositorio padre
echo -e "${CYAN}📁 REPOSITORIO PADRE${NC}"
echo -e "${GRAY}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

parent_remote=$(git remote get-url origin 2>&1)
if echo "$parent_remote" | grep -q "beautystyle.git"; then
    echo -e "${GREEN}✅ Remote configurado correctamente: $parent_remote${NC}"
else
    echo -e "${RED}❌ Remote incorrecto: $parent_remote${NC}"
    echo -e "${YELLOW}   Esperado: https://github.com/$GITHUB_USER/beautystyle.git${NC}"
    all_good=false
fi

parent_branch=$(git branch --show-current)
if [ "$parent_branch" = "main" ]; then
    echo -e "${GREEN}✅ Rama actual: $parent_branch${NC}"
else
    echo -e "${YELLOW}⚠️  Rama actual: $parent_branch (debería ser 'main')${NC}"
fi

parent_status=$(git status --porcelain)
if [ -z "$parent_status" ]; then
    echo -e "${GREEN}✅ Repositorio padre limpio (sin cambios sin commitear)${NC}"
else
    echo -e "${YELLOW}⚠️  Hay cambios sin commitear en el repositorio padre${NC}"
fi

echo ""

# Verificar cada subrepositorio
for submodule in "${SUBMODULES[@]}"; do
    IFS=':' read -r name repo <<< "$submodule"
    sub_path="$REPO_DIR/$name"
    expected_remote="https://github.com/$GITHUB_USER/$repo.git"
    
    echo -e "${CYAN}📁 SUBREPOSITORIO: $name${NC}"
    echo -e "${GRAY}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    
    if [ ! -d "$sub_path" ]; then
        echo -e "${RED}❌ Carpeta no existe: $sub_path${NC}"
        all_good=false
        echo ""
        continue
    fi
    
    cd "$sub_path"
    
    # Verificar si es un repositorio git
    if [ ! -d ".git" ]; then
        echo -e "${RED}❌ No es un repositorio git${NC}"
        all_good=false
    else
        echo -e "${GREEN}✅ Es un repositorio git${NC}"
        
        # Verificar remote
        sub_remote=$(git remote get-url origin 2>&1)
        if [ "$sub_remote" = "$expected_remote" ]; then
            echo -e "${GREEN}✅ Remote configurado correctamente: $sub_remote${NC}"
        else
            echo -e "${RED}❌ Remote incorrecto: $sub_remote${NC}"
            echo -e "${YELLOW}   Esperado: $expected_remote${NC}"
            all_good=false
        fi
        
        # Verificar rama
        sub_branch=$(git branch --show-current)
        if [ "$sub_branch" = "main" ]; then
            echo -e "${GREEN}✅ Rama actual: $sub_branch${NC}"
        else
            echo -e "${YELLOW}⚠️  Rama actual: $sub_branch (debería ser 'main')${NC}"
        fi
        
        # Verificar si el repositorio remoto existe
        echo -e "${GRAY}   Verificando repositorio remoto...${NC}"
        if git ls-remote --heads origin main &>/dev/null; then
            echo -e "${GREEN}✅ Repositorio remoto existe y es accesible${NC}"
            
            # Verificar si hay commits
            if git ls-remote --heads origin main | grep -q "refs/heads/main"; then
                echo -e "${GREEN}✅ Repositorio remoto tiene commits${NC}"
            else
                echo -e "${YELLOW}⚠️  Repositorio remoto existe pero está vacío${NC}"
                echo -e "${YELLOW}   Ejecuta: git push -u origin main${NC}"
            fi
        else
            echo -e "${RED}❌ Repositorio remoto no existe o no es accesible${NC}"
            echo -e "${YELLOW}   Crea el repositorio en GitHub: $repo${NC}"
            all_good=false
        fi
        
        # Verificar estado
        sub_status=$(git status --porcelain)
        if [ -z "$sub_status" ]; then
            echo -e "${GREEN}✅ Repositorio limpio (sin cambios sin commitear)${NC}"
        else
            echo -e "${YELLOW}⚠️  Hay cambios sin commitear${NC}"
        fi
        
        # Verificar sincronización con el padre
        echo -e "${GRAY}   Verificando sincronización con padre...${NC}"
        parent_files=$(find . -type f -not -path "./.git/*" -not -path "*/node_modules/*" -not -path "*/.dart_tool/*" 2>/dev/null | wc -l)
        if [ "$parent_files" -gt 0 ]; then
            echo -e "${GREEN}✅ Carpeta tiene $parent_files archivos (sincronizado con padre)${NC}"
        else
            echo -e "${YELLOW}⚠️  Carpeta parece estar vacía${NC}"
        fi
    fi
    
    cd "$REPO_DIR"
    echo ""
done

# Verificar scripts de sincronización
echo -e "${CYAN}📜 SCRIPTS DE SINCRONIZACIÓN${NC}"
echo -e "${GRAY}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

scripts=(
    "sync-to-subrepos.ps1"
    "sync-to-subrepos.sh"
    "sync-from-subrepos.ps1"
    "sync-from-subrepos.sh"
    "setup-subrepos.ps1"
    "setup-subrepos.sh"
)

for script in "${scripts[@]}"; do
    script_path="$REPO_DIR/scripts/$script"
    if [ -f "$script_path" ]; then
        echo -e "${GREEN}✅ $script existe${NC}"
    else
        echo -e "${RED}❌ $script no existe${NC}"
        all_good=false
    fi
done

echo ""

# Resumen final
echo -e "${CYAN}📊 RESUMEN${NC}"
echo -e "${GRAY}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

if [ "$all_good" = true ]; then
    echo -e "${GREEN}✅ Todo está configurado correctamente!${NC}"
    echo ""
    echo -e "${BLUE}🎉 Puedes usar los scripts de sincronización:${NC}"
    echo -e "${NC}   ./scripts/sync-to-subrepos.sh all"
    echo -e "${NC}   ./scripts/sync-from-subrepos.sh all"
else
    echo -e "${YELLOW}⚠️  Hay algunos problemas que necesitan atención${NC}"
    echo ""
    echo -e "Revisa los errores arriba y:"
    echo -e "1. Crea los repositorios faltantes en GitHub"
    echo -e "2. Configura los remotes correctamente"
    echo -e "3. Ejecuta: ./scripts/setup-subrepos.sh"
fi

echo ""
