# Script para compilar la aplicación VOLTIUM a APK

Write-Host "=== VOLTIUM Flutter - Compilador de APK ===" -ForegroundColor Cyan
Write-Host ""

# Verificar que Flutter está instalado
Write-Host "Verificando instalación de Flutter..." -ForegroundColor Yellow
$flutterCheck = flutter --version
if ($LASTEXITCODE -ne 0) {
    Write-Host "ERROR: Flutter no está instalado o no está en el PATH" -ForegroundColor Red
    exit 1
}
Write-Host "Flutter encontrado!" -ForegroundColor Green
Write-Host ""

# Limpiar builds anteriores
Write-Host "Limpiando builds anteriores..." -ForegroundColor Yellow
flutter clean
Write-Host ""

# Obtener dependencias
Write-Host "Obteniendo dependencias..." -ForegroundColor Yellow
flutter pub get
Write-Host ""

# Menú de opciones
Write-Host "Selecciona el tipo de build:" -ForegroundColor Cyan
Write-Host "1. APK Debug (rápido, para pruebas)" -ForegroundColor White
Write-Host "2. APK Release (optimizado, para producción)" -ForegroundColor White
Write-Host "3. APK Release dividido por arquitectura (tamaño reducido)" -ForegroundColor White
Write-Host "4. AAB (Android App Bundle - para Google Play)" -ForegroundColor White
Write-Host ""

$choice = Read-Host "Ingresa tu opción (1-4)"

switch ($choice) {
    "1" {
        Write-Host ""
        Write-Host "Compilando APK Debug..." -ForegroundColor Yellow
        flutter build apk --debug
        $outputPath = "build\app\outputs\flutter-apk\app-debug.apk"
    }
    "2" {
        Write-Host ""
        Write-Host "Compilando APK Release..." -ForegroundColor Yellow
        flutter build apk --release
        $outputPath = "build\app\outputs\flutter-apk\app-release.apk"
    }
    "3" {
        Write-Host ""
        Write-Host "Compilando APK Release dividido por arquitectura..." -ForegroundColor Yellow
        flutter build apk --split-per-abi --release
        $outputPath = "build\app\outputs\flutter-apk\"
    }
    "4" {
        Write-Host ""
        Write-Host "Compilando Android App Bundle..." -ForegroundColor Yellow
        flutter build appbundle --release
        $outputPath = "build\app\outputs\bundle\release\app-release.aab"
    }
    default {
        Write-Host "Opción inválida. Saliendo..." -ForegroundColor Red
        exit 1
    }
}

Write-Host ""
if ($LASTEXITCODE -eq 0) {
    Write-Host "¡Compilación exitosa!" -ForegroundColor Green
    Write-Host ""
    Write-Host "El archivo se encuentra en:" -ForegroundColor Cyan
    Write-Host $outputPath -ForegroundColor White
    Write-Host ""
    
    # Preguntar si desea abrir la carpeta
    $openFolder = Read-Host "¿Deseas abrir la carpeta de salida? (S/N)"
    if ($openFolder -eq "S" -or $openFolder -eq "s") {
        if ($choice -eq "3") {
            explorer.exe "build\app\outputs\flutter-apk\"
        } else {
            $folder = Split-Path -Parent $outputPath
            explorer.exe $folder
        }
    }
    
    Write-Host ""
    Write-Host "Información del APK:" -ForegroundColor Cyan
    if ($choice -ne "3") {
        $size = (Get-Item $outputPath).Length / 1MB
        Write-Host "Tamaño: $([math]::Round($size, 2)) MB" -ForegroundColor White
    } else {
        Write-Host "Múltiples APKs generados en la carpeta" -ForegroundColor White
    }
} else {
    Write-Host ""
    Write-Host "ERROR: La compilación falló. Revisa los mensajes de error arriba." -ForegroundColor Red
}

Write-Host ""
Write-Host "Presiona cualquier tecla para salir..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
