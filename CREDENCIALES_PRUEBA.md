# 🎮 Registro de Usuario - VOLTIUM

## ℹ️ Información Importante

Esta aplicación está **conectada a Supabase** para almacenar los perfiles de usuario, sesiones y estadísticas de juego.

**URL Supabase:** `https://esvonxxkcujuaaxifjsw.supabase.co`

---

## ✨ Sistema de Registro

### Primera vez que abres la app:
1. La aplicación mostrará un formulario de registro con **5 campos**:
   - **ID**: Tu identificador único (Ej: A12345, TEST001)
   - **Edad**: Tu edad en años (Ej: 18, 20, 22)
   - **Sexo**: Selecciona M, F u Otro
   - **Carrera**: Tu carrera (Ej: Ingeniería Electrónica)
   - **Grupo**: Tu grupo escolar (Ej: 5A, 3B, 7C)
2. Haz clic en **"Guardar Perfil"**
3. El perfil se guardará en **Supabase** y localmente en el dispositivo
4. ¡Listo! Ya puedes usar la aplicación

### Acceso automático:
- La próxima vez que abras la app, entrarás automáticamente
- Tus datos se sincronizan con Supabase
- El contador de sesiones se incrementa cada vez que abres la app
- Todas las partidas se registran en la nube

---

## 🗄️ Estructura de Base de Datos (Supabase)

### Tabla: `USERS`
```sql
- user_id (text, primary key)
- edad (text)
- sexo (text)
- carrera (text)
- grupo (text)
```

### Tabla: `sesion`
```sql
- user_id (text, foreign key)
- sesiones (int) - Número de veces que ha abierto la app
- tiempo (text) - Tiempo total jugado en formato HH:MM:SS
- partidas (int) - Número total de partidas jugadas
```

### Tabla: `partida`
```sql
- user_id (text, foreign key)
- numero_partida (int)
- tiempo (text) - Duración de la partida en formato HH:MM:SS
- estado (text) - 'Ganada' o 'Perdida'
- movimientos (int) - Número de fichas jugadas en la partida
```

---

## 🎯 Datos de Prueba Sugeridos

### Usuario 1 - Estudiante de Electrónica
```
ID: TEST001
Edad: 20
Sexo: M
Carrera: Ingeniería Electrónica
Grupo: 5A
```

### Usuario 2 - Estudiante de Mecatrónica
```
ID: DEMO2024
Edad: 22
Sexo: F
Carrera: Ingeniería Mecatrónica
Grupo: 3B
```

### Usuario 3 - Estudiante de Sistemas
```
ID: ESTUDIANTE
Edad: 19
Sexo: Otro
Carrera: Ingeniería en Sistemas
Grupo: 7C
```

### Usuario 4 - Profesor
```
ID: PROF001
Edad: 35
Sexo: M
Carrera: Docente
Grupo: N/A
```

---

## 🎮 Flujo de Prueba Recomendado

### Primera Prueba:
1. **Registrar** un nuevo usuario con uno de los datos sugeridos
2. **Verificar** que aparece la pantalla principal con 3 botones (JUGAR, AYUDA, SALIR)
3. Click en **AYUDA** para ver:
   - Menú de ayuda emergente (overlay)
   - Opción "Código de Colores" muestra imagen de resistencia
   - Opción "Video Explicativo" abre YouTube
4. Click en **JUGAR** para iniciar el juego de dominó de colores
5. Jugar una partida completa
6. Al terminar, **verificar** que los datos se guardaron en Supabase

### Verificar en Supabase:
1. Ir a: https://esvonxxkcujuaaxifjsw.supabase.co
2. Iniciar sesión con las credenciales de administrador
3. Ver tabla `USERS` - debe aparecer el nuevo usuario
4. Ver tabla `sesion` - debe mostrar 1 sesión
5. Ver tabla `partida` - debe mostrar la partida jugada

---

## 🗑️ Reiniciar la Aplicación

Si deseas empezar de cero:

### Opción 1: Limpiar datos locales
```bash
flutter clean
flutter pub get
flutter run
```

### Opción 2: Borrar perfil local manualmente
1. Abre DevTools (F12 en Chrome)
2. Application → Storage → Clear site data
3. Recarga la página

### Opción 3: Borrar datos de Supabase
1. Accede al panel de Supabase
2. Ve a Table Editor
3. Elimina las filas correspondientes al usuario de prueba

---

## 🔒 Seguridad

- **API Key**: Se utiliza la clave pública de Supabase (anon key)
- **Datos**: Se almacenan en la nube de Supabase
- **Sincronización**: Los datos locales se usan para acceso rápido
- **Sin contraseñas**: El sistema no requiere autenticación con contraseña

---

## ⚙️ Configuración de Supabase

### URL y API Key (ya configuradas):
```dart
const String SUPABASE_URL = "https://esvonxxkcujuaaxifjsw.supabase.co";
const String SUPABASE_API_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...";
```

Estos valores están en el archivo: `lib/services/db_manager.dart`

---

## 💡 Consejos para Pruebas

1. **Prueba el registro** con diferentes datos:
   - IDs únicos para cada usuario
   - Edades variadas
   - Diferentes sexos y carreras

2. **Prueba el juego de dominó**:
   - Juega varias partidas
   - Gana y pierde partidas
   - Verifica que el tiempo se registre correctamente

3. **Verifica la persistencia**:
   - Cierra y vuelve a abrir la app
   - Debes entrar automáticamente
   - Las sesiones deben incrementarse

4. **Prueba la ayuda**:
   - Abre el menú de ayuda (overlay)
   - Ve el código de colores
   - Abre el video explicativo

---

## ✅ Verificación Rápida

Para verificar que todo funciona:

```bash
# 1. Limpiar
flutter clean

# 2. Instalar dependencias
flutter pub get

# 3. Ejecutar
flutter run -d chrome

# 4. Registrar usuario
# (En la app: completa el formulario con 5 campos)

# 5. Jugar una partida
# (Click en JUGAR → Juega el dominó de colores)

# 6. Ver ayuda
# (Click en AYUDA → Prueba las opciones)

# 7. Verificar Supabase
# (Accede al panel y revisa las tablas)
```

---

## 🚀 Siguiente Paso: Compilar APK

Una vez que todo funcione en web, compila el APK:

```bash
flutter build apk --release
```

O usa el script de PowerShell:

```powershell
.\build_apk.ps1
```

---

**¡Listo para probar!** 🎉

Recuerda: Esta es una traducción fiel del código Python original, usando Supabase como base de datos en la nube.
