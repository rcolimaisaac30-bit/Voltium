# Script para desplegar Flutter Web en GitHub Pages
# Autor: GitHub Copilot
# Fecha: 2025-10-23

Write-Host "🚀 Iniciando despliegue de Voltium Web a GitHub Pages..." -ForegroundColor Cyan

# 1. Limpiar build anterior
Write-Host "`n📦 Limpiando builds anteriores..." -ForegroundColor Yellow
flutter clean

# 2. Build para web
Write-Host "`n🔨 Compilando versión web..." -ForegroundColor Yellow
flutter build web --release --base-href "/VOLTIUM_2/"

# Verificar que el build fue exitoso
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Error en el build. Abortando..." -ForegroundColor Red
    exit 1
}

Write-Host "`n✅ Build completado exitosamente" -ForegroundColor Green

# 3. Instrucciones para subir a GitHub Pages
Write-Host "`n📝 PASOS PARA SUBIR A GITHUB PAGES:" -ForegroundColor Cyan
Write-Host "================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "OPCIÓN A - Deploy Manual:" -ForegroundColor Yellow
Write-Host "1. Ve a tu repositorio en GitHub" -ForegroundColor White
Write-Host "2. Settings > Pages" -ForegroundColor White
Write-Host "3. Source: Deploy from a branch" -ForegroundColor White
Write-Host "4. Branch: Selecciona 'gh-pages' (si existe) o crea una nueva rama" -ForegroundColor White
Write-Host ""
Write-Host "5. Ejecuta estos comandos para crear la rama gh-pages:" -ForegroundColor White
Write-Host "   cd build/web" -ForegroundColor Gray
Write-Host "   git init" -ForegroundColor Gray
Write-Host "   git add ." -ForegroundColor Gray
Write-Host "   git commit -m 'Deploy Flutter Web'" -ForegroundColor Gray
Write-Host "   git branch -M gh-pages" -ForegroundColor Gray
Write-Host "   git remote add origin https://github.com/MemphisOmar/VOLTIUM_2.git" -ForegroundColor Gray
Write-Host "   git push -f origin gh-pages" -ForegroundColor Gray
Write-Host ""
Write-Host "OPCIÓN B - Deploy Automático (Recomendado):" -ForegroundColor Yellow
Write-Host "Ejecuta: .\deploy_auto.ps1" -ForegroundColor White
Write-Host ""
Write-Host "================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "📁 Los archivos web están en: build\web\" -ForegroundColor Green
Write-Host "🌐 Tu app estará disponible en:" -ForegroundColor Green
Write-Host "   https://memphisomar.github.io/VOLTIUM_2/" -ForegroundColor Cyan
Write-Host ""
