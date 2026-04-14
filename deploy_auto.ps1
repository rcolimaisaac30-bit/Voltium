# Script AUTOMÁTICO para desplegar a GitHub Pages
# Este script hace todo el proceso automáticamente

Write-Host "🚀 Deploy AUTOMÁTICO a GitHub Pages" -ForegroundColor Cyan
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host ""

# Verificar que estamos en el directorio correcto
if (-not (Test-Path "pubspec.yaml")) {
    Write-Host "❌ Error: Ejecuta este script desde la raíz del proyecto Flutter" -ForegroundColor Red
    exit 1
}

# 1. Limpiar y compilar
Write-Host "📦 Paso 1/4: Limpiando proyecto..." -ForegroundColor Yellow
flutter clean

Write-Host "`n🔨 Paso 2/4: Compilando versión web..." -ForegroundColor Yellow
flutter build web --release --base-href "/VOLTIUM_2/"

if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Error en la compilación" -ForegroundColor Red
    exit 1
}

# 2. Navegar a build/web
Write-Host "`n📂 Paso 3/4: Preparando archivos..." -ForegroundColor Yellow
Set-Location build/web

# 3. Inicializar repo y subir a gh-pages
Write-Host "`n⬆️  Paso 4/4: Subiendo a GitHub Pages..." -ForegroundColor Yellow

# Eliminar .git si existe
if (Test-Path ".git") {
    Remove-Item -Recurse -Force .git
}

git init
git add .
git commit -m "Deploy Flutter Web - $(Get-Date -Format 'yyyy-MM-dd HH:mm')"
git branch -M gh-pages
git remote add origin https://github.com/MemphisOmar/VOLTIUM_2.git 2>$null

# Push forzado (sobrescribe la rama gh-pages)
git push -f origin gh-pages

if ($LASTEXITCODE -eq 0) {
    Write-Host "`n✅ ¡DESPLIEGUE EXITOSO!" -ForegroundColor Green
    Write-Host "=====================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "🌐 Tu app estará disponible en unos minutos en:" -ForegroundColor Cyan
    Write-Host "   https://memphisomar.github.io/VOLTIUM_2/" -ForegroundColor White
    Write-Host ""
    Write-Host "📝 Pasos finales en GitHub:" -ForegroundColor Yellow
    Write-Host "   1. Ve a: https://github.com/MemphisOmar/VOLTIUM_2/settings/pages" -ForegroundColor White
    Write-Host "   2. Verifica que 'Source' esté en 'Deploy from a branch'" -ForegroundColor White
    Write-Host "   3. Verifica que 'Branch' sea 'gh-pages' y carpeta '/ (root)'" -ForegroundColor White
    Write-Host "   4. Guarda y espera 2-5 minutos" -ForegroundColor White
    Write-Host ""
} else {
    Write-Host "`n❌ Error al hacer push a GitHub" -ForegroundColor Red
    Write-Host "Posibles causas:" -ForegroundColor Yellow
    Write-Host "  - No tienes permisos en el repositorio" -ForegroundColor White
    Write-Host "  - Necesitas autenticarte (usa GitHub CLI o Personal Access Token)" -ForegroundColor White
}

# Volver al directorio original
Set-Location ../..

Write-Host ""
