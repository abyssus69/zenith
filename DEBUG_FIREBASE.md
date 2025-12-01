## ⚠️ CHECKLIST PARA RESOLVER PROBLEMAS DE REGISTRO

### 1. 🔧 Configuración de Firebase Console (IMPORTANTE)

Ve a tu Firebase Console: https://console.firebase.google.com/project/zenith-transporte-dev-238d1

#### A. Habilitar Authentication
1. En el menú lateral, selecciona **"Authentication"**
2. Ve a la pestaña **"Sign-in method"**
3. Busca **"Email/Password"** en la lista
4. **Habilítalo si está deshabilitado** (este es el error más común)
5. **NO habilites** "Email link (passwordless sign-in)" a menos que lo necesites

#### B. Verificar Dominios Autorizados
1. En la misma sección "Sign-in method"
2. Scroll hacia abajo hasta **"Authorized domains"**
3. Asegúrate que estos dominios estén en la lista:
   - `localhost`
   - `127.0.0.1:3000`
   - Tu dominio si tienes uno

### 2. 🔧 Configuración del Proyecto

#### A. Verificar Firebase Project ID
- Tu project ID: `zenith-transporte-dev-238d1`
- ¿Es correcto? ¿Tienes permisos de administrador?

#### B. Verificar Firestore
1. Ve a **"Firestore Database"**
2. Crear la base de datos si no existe
3. **Importante**: Configura las reglas de seguridad:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Permitir operaciones para usuarios autenticados
    match /{document=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

### 3. 🔧 Debugging

En el DevTools del navegador (F12), verifica:
1. **Console** - busca mensajes con 🔧, ✅, ❌
2. **Network** - verifica que las llamadas a Firebase no fallen
3. **Application** > Storage > IndexedDB - debería ver datos de Firebase

### 4. ⚡ Prueba Rápida

Si después de verificar lo anterior sigue sin funcionar:

1. Prueba crear una cuenta con estos datos de test:
   - Email: `test@ejemplo.com`
   - Contraseña: `123456789` (al menos 6 caracteres)
   - Nombre: `Test`
   - Apellido: `Usuario`

2. Verifica en el navegador el Console (F12) los mensajes de debug

### 5. 🚨 Errores Comunes

- **"operation-not-allowed"** = Email/Password no habilitado en Firebase Console
- **"network-request-failed"** = Problema de conexión o configuración incorrecta
- **"invalid-api-key"** = API Key incorrecta
- **"weak-password"** = Contraseña menos de 6 caracteres

---

**PRÓXIMOS PASOS:**
1. Verifica Firebase Console first
2. Intenta registrarte nuevamente
3. Comparte conmigo los mensajes que aparecen en la consola del navegador (F12)