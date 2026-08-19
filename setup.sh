#!/bin/bash

# Script de Setup para ParaBank Cypress Framework
# Este script automatiza la configuración inicial del proyecto

echo "================================"
echo "ParaBank Cypress Framework Setup"
echo "================================"
echo ""

# Verificar si Node.js está instalado
if ! command -v node &> /dev/null
then
    echo "❌ Node.js no está instalado."
    echo "Por favor, descarga e instala Node.js desde https://nodejs.org/"
    exit 1
fi

echo "✅ Node.js encontrado: $(node --version)"
echo "✅ npm encontrado: $(npm --version)"
echo ""

# Instalar dependencias
echo "📦 Instalando dependencias..."
npm install

if [ $? -ne 0 ]
then
    echo "❌ Error al instalar dependencias"
    exit 1
fi

echo "✅ Dependencias instaladas correctamente"
echo ""

# Crear archivo .env si no existe
if [ ! -f .env ]
then
    echo "📝 Creando archivo .env..."
    cp .env.example .env
    echo "✅ Archivo .env creado"
    echo "   Edita .env con tus credenciales antes de ejecutar tests"
else
    echo "✅ Archivo .env ya existe"
fi

echo ""

# Crear directorios necesarios
echo "📁 Creando directorios..."
mkdir -p cypress/videos
mkdir -p cypress/screenshots
mkdir -p cypress/reports
mkdir -p cypress/fixtures
echo "✅ Directorios creados"

echo ""
echo "================================"
echo "✅ Setup completado!"
echo "================================"
echo ""
echo "Próximos pasos:"
echo "1. Edita el archivo .env con tus credenciales"
echo "2. Ejecuta: npm test"
echo "3. Para UI interactivo: npm run test:open"
echo ""
echo "Documentación:"
echo "- README.md - Guía general"
echo "- MIGRATION_GUIDE.md - Guía de migración desde Playwright"
echo ""
