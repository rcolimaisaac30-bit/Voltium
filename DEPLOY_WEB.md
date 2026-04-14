# Guía Rápida: Desplegar Voltium Web a GitHub Pages

## 🎯 Métodos de Despliegue

### **Opción 1: Automático con GitHub Actions (Recomendado)**
Se despliega automáticamente cada vez que hagas push a `main`.

**Configuración (solo una vez):**
1. Ve a tu repositorio en GitHub
2. Settings > Pages
3. Source: **Deploy from a branch**
4. Branch: **gh-pages** | Carpeta: **/ (root)**
5. Guarda

Después, cada vez que hagas `git push`, se desplegará automáticamente.

---

### **Opción 2: Deploy Manual con Script**
Ejecuta el script PowerShell:

```powershell
cd voltium_flutter
.\deploy_auto.ps1
```

Esto compilará y subirá tu app a GitHub Pages.

---

### **Opción 3: Deploy Manual Paso a Paso**

```powershell
# 1. Compilar
flutter build web --release --base-href "/VOLTIUM_2/"

# 2. Ir a build/web
cd build/web

# 3. Crear repo Git y subir
git init
git add .
git commit -m "Deploy web"
git branch -M gh-pages
git remote add origin https://github.com/MemphisOmar/VOLTIUM_2.git
git push -f origin gh-pages

# 4. Volver a la raíz
cd ../..
```

---

## 🌐 URL de tu App

Después del deploy (tarda 2-5 minutos), tu app estará en:

**https://memphisomar.github.io/VOLTIUM_2/**

---

## 📱 Compatible con:
- ✅ iOS (Safari, Chrome)
- ✅ Android (Chrome, Firefox)
- ✅ Windows/Mac/Linux (todos los navegadores)

---

## 🔧 Problemas Comunes

**Error de autenticación al hacer push:**
- Necesitas autenticarte con GitHub
- Usa GitHub CLI: `gh auth login`
- O configura un Personal Access Token

**La página no carga:**
- Espera 5 minutos después del primer deploy
- Verifica que en Settings > Pages esté configurado `gh-pages`
- Revisa que la URL tenga `/VOLTIUM_2/` al final

**Problemas con la base de datos:**
- Verifica que Supabase permita el dominio `*.github.io`
- Revisa las políticas CORS en Supabase

---

## 📊 Alternativas Gratuitas

Si necesitas más features:

| Plataforma | Ventaja | Límite |
|---|---|---|
| **Netlify** | Deploy con drag & drop | 100GB/mes |
| **Vercel** | Muy rápido | 100GB/mes |
| **Firebase Hosting** | CDN global | 10GB storage |

Para todas estas, solo necesitas arrastrar la carpeta `build/web`.
