# VOLTIUM Flutter - Guía Rápida

## 🚀 Inicio Rápido

### 1. Instalar Dependencias
```bash
flutter pub get
```

### 2. Ejecutar en Modo Desarrollo
```bash
flutter run
```

### 3. Compilar APK
```bash
# APK Debug (para pruebas)
flutter build apk --debug

# APK Release (para producción)
flutter build apk --release

# APK optimizado por arquitectura (recomendado)
flutter build apk --split-per-abi --release
```

## 📱 Usar el Script de Compilación

### Windows PowerShell:
```powershell
.\build_apk.ps1
```

Este script te guiará paso a paso para compilar tu APK.

## 🎮 Características Principales

### Pantallas
- **Login/Registro**: Autenticación de usuarios
- **Pantalla Principal**: Dashboard con modos de juego
- **Juego**: Aprende códigos de colores de resistencias
- **Perfil**: Estadísticas y progreso del usuario
- **Ayuda**: Tutorial completo

### Funcionalidades
- ✅ Base de datos SQLite local
- ✅ Sistema de sesiones
- ✅ Encriptación de contraseñas
- ✅ Sistema de niveles y XP
- ✅ Historial de partidas
- ✅ Múltiples modos de dificultad

## 🔧 Solución de Problemas

### Error: "Flutter SDK not found"
```bash
# Verificar instalación
flutter doctor
```

### Error: "No devices available"
```bash
# Ver dispositivos disponibles
flutter devices

# Iniciar emulador Android
flutter emulators --launch <emulator_id>
```

### Error: "Build failed"
```bash
# Limpiar y reconstruir
flutter clean
flutter pub get
flutter build apk --release
```

## 📦 Ubicación de los APKs

Después de compilar, los APKs se encuentran en:

- **Debug**: `build/app/outputs/flutter-apk/app-debug.apk`
- **Release**: `build/app/outputs/flutter-apk/app-release.apk`
- **Split APKs**: `build/app/outputs/flutter-apk/`
  - `app-armeabi-v7a-release.apk` (ARM 32-bit)
  - `app-arm64-v8a-release.apk` (ARM 64-bit)
  - `app-x86_64-release.apk` (x86 64-bit)

## 🎯 Flujo de Usuario

1. **Primera vez**:
   - Abrir app → Registrarse → Crear cuenta

2. **Usuario existente**:
   - Abrir app → Iniciar sesión → Jugar

3. **Juego**:
   - Seleccionar dificultad → Responder preguntas → Ganar XP

## 📊 Base de Datos

La app usa SQLite local con las siguientes tablas:

- **users**: Información de usuarios
- **game_history**: Historial de partidas
- **achievements**: Logros desbloqueados

## 🎨 Personalización

### Cambiar colores del tema
Editar `lib/main.dart`:
```dart
theme: ThemeData(
  primarySwatch: Colors.blue, // Cambiar aquí
  // ...
)
```

### Agregar nuevas imágenes
1. Copiar imagen a `assets/images/`
2. Ya está lista para usar con `Image.asset()`

## 🔐 Seguridad

- Las contraseñas se hashean con SHA-256
- Los datos se almacenan localmente (SQLite)
- Las sesiones se gestionan con SharedPreferences

## 📈 Sistema de Niveles

- Cada 1000 XP = 1 nivel
- XP = Puntuación del juego / 10
- El nivel se actualiza automáticamente

## 🏆 Puntuación

- Respuesta correcta: +100 puntos
- Respuesta incorrecta: -1 vida
- 3 vidas por partida
- 60 segundos por partida

## 📱 Requisitos del Dispositivo

- Android 5.0 (API 21) o superior
- ~50 MB de espacio libre
- Conexión a internet NO requerida

## 🛠️ Comandos Útiles

```bash
# Verificar estado de Flutter
flutter doctor

# Ver dispositivos conectados
flutter devices

# Ejecutar en modo release
flutter run --release

# Ver logs en tiempo real
flutter logs

# Analizar el tamaño del APK
flutter build apk --analyze-size

# Ejecutar tests
flutter test

# Formatear código
flutter format .

# Analizar código
flutter analyze
```

## 📞 Soporte

Si encuentras problemas:
1. Revisa los logs con `flutter logs`
2. Limpia el proyecto con `flutter clean`
3. Reinstala dependencias con `flutter pub get`
4. Verifica la configuración con `flutter doctor`

---

¡Disfruta desarrollando con VOLTIUM! 🎉
