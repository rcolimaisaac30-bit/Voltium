## ✅ Archivos Creados

He creado los siguientes archivos para facilitar el despliegue:

### 📝 Scripts de Despliegue

1. **`deploy_auto.ps1`** - Script automático para desplegar con un solo comando
2. **`deploy_web.ps1`** - Script con instrucciones paso a paso
3. **`.github/workflows/deploy.yml`** - Despliegue automático con GitHub Actions
4. **`DEPLOY_WEB.md`** - Guía completa de despliegue

---

## 🚀 Cómo Usar (Método Más Fácil)

### Opción A: Deploy Automático (Recomendado)

```powershell
cd voltium_flutter
.\deploy_auto.ps1
```

Este script:
- ✅ Limpia builds anteriores
- ✅ Compila la versión web
- ✅ Sube automáticamente a GitHub Pages
- ✅ Te da la URL de tu app

### Opción B: GitHub Actions (Deploy en cada push)

1. **Habilita GitHub Pages:**
   - Ve a: https://github.com/MemphisOmar/VOLTIUM_2/settings/pages
   - Source: **Deploy from a branch**
   - Branch: **gh-pages** | Carpeta: **/ (root)**
   - Guarda

2. **Haz push de estos nuevos archivos:**
   ```powershell
   git add .
   git commit -m "Add GitHub Pages deployment"
   git push origin main
   ```

3. **¡Listo!** Cada vez que hagas push, se desplegará automáticamente.

---

## 🌐 URL de Tu App

Después del despliegue, tu juego estará disponible en:

**https://memphisomar.github.io/VOLTIUM_2/**

Compatible con:
- ✅ iPhone/iPad (Safari, Chrome)
- ✅ Android (Chrome, Firefox)
- ✅ PC/Mac (todos los navegadores)

---

## 🎮 Funcionalidades

Tu app web tendrá:
- ✅ Conexión a Supabase (base de datos)
- ✅ Apertura de videos de YouTube
- ✅ Guardado de puntajes
- ✅ Sistema de login
- ✅ Juego completo

---

## 🔧 Troubleshooting

**Si no puedes hacer push:**
```powershell
# Autentícate con GitHub CLI
gh auth login
```

**Si la página no carga:**
- Espera 5 minutos después del primer deploy
- Verifica la configuración en Settings > Pages

**Si hay error con Supabase:**
- Verifica que Supabase permita el dominio `*.github.io` en las políticas CORS

---

## 📊 Otras Opciones Gratuitas

Si prefieres otra plataforma:

### **Netlify** (Muy fácil)
1. Ve a https://app.netlify.com
2. Arrastra la carpeta `build/web`
3. ¡Listo!

### **Vercel** (Muy rápido)
1. Ve a https://vercel.com
2. Importa tu repo de GitHub
3. Configura build: `cd voltium_flutter && flutter build web`
4. Deploy

### **Firebase Hosting**
```powershell
npm install -g firebase-tools
firebase login
firebase init hosting
firebase deploy
```

---

## 📱 Compartir con Usuarios

Una vez desplegado, solo comparte la URL:
**https://memphisomar.github.io/VOLTIUM_2/**

Los usuarios pueden:
- Agregar a pantalla de inicio (funciona como app nativa)
- Jugar sin instalar nada
- Funciona offline (después de la primera carga)

---

¿Necesitas ayuda? Revisa `DEPLOY_WEB.md` para más detalles.
