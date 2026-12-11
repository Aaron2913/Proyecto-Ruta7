# Configuración de autenticación Supabase

Ejecutar Flutter con:

```powershell
flutter run --dart-define=SUPABASE_URL=https://tu-proyecto.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=tu_publishable_key
```

Configurar en Supabase Auth:

- Proveedor de correo habilitado y plantilla OTP que muestre `{{ .Token }}`.
- Proveedor SMS habilitado para cambios/verificación de teléfono y plantillas OTP.
- Trigger de `auth.users` que cree `public.profiles`.
- Columnas `id`, `first_name`, `last_name`, `phone`, `phone_verified`, `role`, `driver_approval_status`, `created_at` y `updated_at`.
- RLS que impida a usuarios cambiar `role`, `phone_verified` y `driver_approval_status`.
- Política para que el usuario autenticado solo lea su propio perfil.

La app usa `signInWithOtp(shouldCreateUser: true)` en registro y `false` en login, `verifyOTP(type: OtpType.email)` para correo, y `updateUser(UserAttributes(phone: ...))` seguido de `verifyOTP(type: OtpType.phoneChange)` para el celular. El teléfono debe verificarse dentro de una sesión iniciada por correo.

La sesión se persiste con el almacenamiento predeterminado de Supabase Flutter. Nunca se almacena una contraseña.

Probar las plantillas y números permitidos mediante la configuración de prueba del proveedor Supabase. No se incluyen credenciales en el repositorio.
