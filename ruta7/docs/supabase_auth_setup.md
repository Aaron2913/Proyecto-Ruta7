# Configuración de autenticación Supabase

Ejecutar Flutter con:

```powershell
flutter run --dart-define=SUPABASE_URL=https://tu-proyecto.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=tu_publishable_key
```

Configurar en Supabase Auth:

- Proveedor de correo habilitado y plantilla OTP que muestre `{{ .Token }}`.
- Trigger de `auth.users` que cree `public.profiles`.
- Columnas `id`, `first_name`, `last_name`, `phone`, `phone_verified`, `role`, `driver_approval_status`, `created_at` y `updated_at`.
- RLS que impida a usuarios cambiar `role`, `phone_verified` y `driver_approval_status`.
- Política para que el usuario autenticado solo lea su propio perfil.

## Envío de correo

El servidor SMTP predeterminado de Supabase es solo para pruebas: limita el envío a direcciones autorizadas de la organización y aplica límites de envío. Para enviar confirmaciones a usuarios externos, configura un proveedor SMTP propio en **Authentication → SMTP Settings**. Usa el host, puerto, usuario, contraseña SMTP y remitente que entrega el proveedor; verifica el dominio/remitente según sus instrucciones. Estas credenciales se guardan únicamente en Supabase, nunca en Flutter ni en `env.json`.

Si la API devuelve `Error sending confirmation email`, revisa la configuración SMTP y la plantilla **Confirm sign up**. Para códigos de correo, la plantilla debe incluir exactamente `{{ .Token }}`. La plantilla **Magic link or OTP** también debe incluirlo para los códigos de inicio de sesión.

Consulta la [guía oficial de SMTP de Supabase](https://supabase.com/docs/guides/auth/auth-smtp) para los límites del SMTP predeterminado y los pasos de configuración.

El registro solo solicita nombre, apellido, correo y tipo de cuenta; la persona confirma el correo con `verifyOTP(type: OtpType.email)` y continúa a inicio. No se envía un SMS ni se exige un teléfono durante el registro. El celular se puede agregar o cambiar desde **Perfil y configuración**, donde se solicita su código de verificación; para ello se configura un proveedor SMS y su plantilla OTP. Los conductores no aprobados continúan en la pantalla de aprobación y pueden acceder a esta configuración.

El inicio de sesión usa `signInWithOtp(shouldCreateUser: false)`. Nunca se almacena una contraseña.

La sesión se persiste con el almacenamiento predeterminado de Supabase Flutter.

Probar las plantillas y números permitidos mediante la configuración de prueba del proveedor Supabase. No se incluyen credenciales en el repositorio.
