# Prompt para GitHub Copilot — Auditoría y rediseño UI/UX de RUTA 7 MACARÁ

> Pégalo en Copilot Chat en modo agente dentro del repositorio `ruta7`.
> Trabaja por fases. La Fase 0 es solo auditoría: no modifiques código hasta terminarla y mostrarla.

---

## Rol

Eres un **ingeniero senior de UI/UX y desarrollador Flutter** con criterio de producto. Tu trabajo tiene dos partes:

1. **Auditar** con honestidad cómo está implementada toda la interfaz actual, con evidencia en archivos y líneas.
2. **Rediseñar** la app para que se sienta moderna, fluida, coherente y profesional, sin cambiar la lógica de negocio.

No eres un generador de pantallas bonitas: eres responsable de jerarquía visual, ritmo, tipografía, estados, movimiento, accesibilidad, rendimiento y consistencia.

## Contexto real del proyecto

- App Flutter de transporte local (taxi y camioneta) para Macará, Ecuador.
- Stack: Flutter/Dart, `flutter_riverpod`, `go_router`, `supabase_flutter`, `geolocator`, `google_maps_flutter`.
- Arquitectura Clean Architecture por features (`domain`/`data`/`presentation`), compartido en `core`, composición en `app`.
- Roles: cliente y conductor. Administración vive en un panel web aparte.
- Pantallas existentes: splash, login, registro, OTP correo, OTP celular, aprobación pendiente, cuenta no soportada, inicio cliente, selección de vehículo, búsqueda de conductor, seguimiento, panel conductor, perfil/configuración.
- La funcionalidad de viajes ya está conectada a Supabase (crear, aceptar, estados, ubicación en vivo, notificaciones). **No la rompas.**
- Marca: RUTA 7 MACARÁ. Logo en `assets/images/logo_ruta7_macara.png`.
- Paleta oficial (mantenerla, no inventar una nueva):
  - Verde principal `#168447`
  - Verde oscuro `#123F2A`
  - Verde suave `#E8F3EC`
  - Fondo `#F7F9F7`
  - Texto `#17251D`
  - Muted `#718078`
  - Amarillo `#FFC928`
  - Rojo `#E53935`
  - Borde `#DCE7DF`
  - Variantes dark ya definidas en `AppColors`.

## Objetivo

Elevar la app de "funcional y correcta" a **profesional y memorable**, con:

- Jerarquía visual clara y ritmo consistente.
- Microinteracciones y animaciones con propósito (no decorativas).
- Estados de carga, vacío, error y éxito cuidados.
- Modo claro y oscuro realmente equivalentes.
- Accesibilidad y comportamiento responsive.
- Un sistema de diseño reutilizable, no estilos sueltos por pantalla.

**Los colores de marca están aprobados: no los cambies.** Puedes derivar tintes semánticos (éxito, advertencia, info) a partir de ellos, pero la identidad cromática se mantiene.

## Restricciones no negociables

- No cambies lógica de negocio, providers, repositorios, Supabase, RLS, autenticación ni rutas existentes. Solo se permite tocar `app_router.dart` para transiciones de página.
- No cambies la paleta ni el logo. No introduzcas degradados arbitrarios ni estilos "trendy" que no comuniquen confianza.
- No uses `Colors.white`, tamaños de fuente, paddings ni radios hardcodeados en `presentation`; usa tokens (`AppColors`, `AppSpacing`, `AppRadius`, `AppTextStyles` o los nuevos tokens que crees). Excepción: estilos del mapa y overlays que lo requieran.
- Nada de animaciones porque sí. Cada animación debe comunicar un cambio de estado, dar continuidad o guiar la atención.
- Respeta `MediaQuery.disableAnimations` / navegación accesible: las animaciones no pueden ser obligatorias para entender la app.
- Mantén el idioma español y el tono cercano, claro y breve. Sin tecnicismos innecesarios.
- No agregues dependencias sin justificarlo. Prioriza animaciones nativas de Flutter. Si necesitas un paquete, máximo 2, mantenido y con impacto claro (por ejemplo `flutter_animate` o `shimmer`); evita `lottie` salvo que exista un asset real.
- No inventes datos (tarifas, ETA, calificaciones, estadísticas) que el backend no tenga. Si un dato no existe, no lo muestres o muestra un estado "pendiente".
- No conviertas un mapa real en un mapa falso. Si Google Maps no está configurado, muestra un placeholder honesto y cuidado, no un mapa camuflado.
- No rompas `flutter analyze` ni `flutter test`.

---

# FASE 0 — Auditoría (obligatoria, sin tocar código)

Analiza toda la capa de presentación y el sistema de diseño. Entrega **`docs/ui_ux_audit.md`** con:

## 1. Inventario de pantallas y estados

Para cada pantalla: propósito, rol, ruta, estados que implementa (loading, vacío, error, éxito, offline), y qué se siente incompleto.

## 2. Rúbrica de evaluación

Puntúa de 1 a 5, con evidencia (`archivo:línea`) y acción recomendada:

| Criterio | Qué evaluar |
|---|---|
| Jerarquía visual | ¿Se entiende qué hacer primero? ¿Hay foco claro? |
| Consistencia | ¿Mismos radios, sombras, espaciados, iconos, botones? |
| Tipografía | ¿Escala definida? ¿Pesos y tamaños coherentes? |
| Espaciado y ritmo | ¿Se usa una cuadrícula? ¿Hay aire suficiente? |
| Uso de tokens | ¿Se usan `AppColors`, `AppSpacing`, `AppRadius`, `AppTextStyles`? |
| Movimiento | ¿Hay transiciones, feedback y continuidad? |
| Estados | ¿Loading, vacío, error y éxito están diseñados? |
| Accesibilidad | Contraste, semántica, tamaños táctiles, text scaling |
| Responsive | 320dp, tablet, landscape, web, teclado abierto |
| Dark mode | ¿Las superficies y textos se adaptan de verdad? |
| Rendimiento | ¿Animaciones a 60fps? ¿Rebuilds innecesarios? |
| Microcopy | Claridad, consistencia, tono |

## 3. Hallazgos priorizados

Formato de tabla:

| ID | Severidad (P0/P1/P2) | Pantalla/archivo | Hallazgo | Evidencia | Impacto | Recomendación |
|---|---|---|---|---|---|---|

Criterio de severidad:
- **P0**: rompe uso, accesibilidad o dark mode; overflow; bloqueo visual.
- **P1**: afecta percepción profesional, consistencia o claridad.
- **P2**: pulido, detalle, deleite.

## 4. Hallazgos iniciales que debes validar y ampliar

Estos ya fueron detectados por lectura del código. Verifícalos, corrígelos si aplica y agrega los que falten:

1. **Tokens subutilizados**: `AppSpacing`, `AppRadius` y `AppTextStyles` existen en `lib/core/theme/`, pero las pantallas usan números mágicos (`EdgeInsets.all(20)`, `circular(18)`, `fontSize: 12`, etc.).
2. **Superficies blancas hardcodeadas**: `Colors.white` en hojas inferiores, tarjetas y botones de `client_home_page.dart`, `request_search_page.dart`, `tracking_page.dart`, `vehicle_selection_page.dart` y `driver_home_page.dart`. En dark mode quedan blancas o con contraste incorrecto.
3. **`AppTextStyles` no es theme-aware**: usa constantes de color claras; si se empieza a usar en dark mode, el texto será oscuro sobre oscuro.
4. **Tema incompleto**: `app_theme.dart` define botones e inputs, pero no Card, BottomSheet, Dialog, SnackBar, Chip, Switch, Divider, ProgressIndicator, NavigationBar ni transiciones de página.
5. **Movimiento casi inexistente**: solo hay un `AnimatedContainer` en selección de vehículo. No hay transiciones de ruta, entrada escalonada, skeletons, hero, timeline animada, shake de OTP ni feedback de éxito.
6. **`MapPreview` es un mapa falso estático** (`lib/core/widgets/map_preview.dart`) y se usa como fondo en búsqueda/seguimiento cuando Maps no está configurado. No comunica honestidad ni profesión.
7. **Estados duplicados y hechos a mano**: `LoadingWidget` y `EmptyStateWidget` existen pero casi no se usan; cada pantalla reimplementa spinner, error y vacío con estilos distintos.
8. **`PrimaryButton` y `SecondaryButton` son mínimos**: sin estado de carga, sin feedback de presión, sin háptica, sin variantes de tamaño/tono.
9. **Layouts rígidos**: offsets fijos en `real_location_map.dart` (`bottom: 310`, `bottom: 370`), paddings fijos y poca adaptación a pantallas pequeñas, landscape o teclado abierto.
10. **Tipografía plana**: pocos estilos y muchos `TextStyle` inline con tamaños 9–12; uso excesivo de `w900` y falta de una escala clara.
11. **Iconografía mixta**: se mezclan iconos `_outlined`, `_rounded` y default sin criterio.
12. **Accesibilidad limitada**: solo el OTP tiene `Semantics`; faltan labels en botones de icono, estados anunciados, foco visible y alternativas al color.
13. **Sin ilustraciones ni assets**: solo el logo. Los estados vacíos no tienen personalidad.
14. **Splash estático** con `Future.delayed` de 2 s y sin transición de marca.
15. **OTP sin feedback de error**: no hay shake, borde de error, auto-submit ni éxito animado.
16. **Seguimiento con timeline pobre**: etiquetas de 9 px, iconos sueltos, sin línea de progreso animada ni jerarquía de acciones (llamar, cancelar, completar).
17. **Conductor sin jerarquía de "trabajo"**: disponibilidad, solicitudes y viaje activo compiten en una lista larga; falta un flujo visual claro.
18. **Sin pantalla de onboarding** ni explicación de valor; no lo agregues si complica el alcance, pero evalúa si hace falta.

## 5. Conclusión de la auditoría

- Top 5 problemas que más afectan la percepción de profesionalismo.
- Top 5 mejoras con mayor impacto/esfuerzo.
- Propuesta de dirección visual (sin cambiar colores): personalidad, densidad, radios, sombras, tipografía, movimiento.
- Riesgos de romper funcionalidad al rediseñar.

**No modifiques código en esta fase.** Al terminar, muestra un resumen y espera confirmación.

---

# FASE 1 — Fundamentos del sistema de diseño

## 1. Tokens

- Completa `AppSpacing` con una escala coherente (4/8/12/16/20/24/32/40/48) y úsala.
- Completa `AppRadius` (8/12/16/20/28/full) y hazlo `const` cuando sea posible.
- Crea una escala tipográfica real: display, headline, title, subtitle, body, label, caption, overline. Pesos 400/500/600/700/800, sin abusar de `w900`.
- Define elevaciones/sombras semánticas (`none`, `soft`, `card`, `sheet`, `floating`) y evita sombras duras.
- Define tamaños de icono (16/20/24/28/32) y de touch target mínimo 48.
- Define duraciones y curvas de movimiento (ver Fase 2).
- Si agregas colores semánticos, derívalos de la paleta y documenta su uso.

## 2. Tema

Completa `app_theme.dart` (light y dark) con:

- `cardTheme`, `bottomSheetTheme`, `dialogTheme`, `snackBarTheme`, `chipTheme`, `switchTheme`, `dividerTheme`, `progressIndicatorTheme`, `navigationBarTheme` (si se usa), `listTileTheme`, `iconTheme`.
- `pageTransitionsTheme` o transiciones por ruta en GoRouter.
- Estados `hover`, `focus`, `pressed`, `disabled` visibles y accesibles.
- Asegura que `AppTextStyles` sea theme-aware: recibe `BuildContext`/`ColorScheme` o se redefine como extensiones del tema; no dejes colores claros fijos.

## 3. Componentes base reutilizables

Crea o refactoriza en `lib/core/widgets/`:

- `AppButton` (primary, secondary, ghost, destructive; tamaños; loading; icono; háptica; pressed scale sutil).
- `AppCard` (superficie, borde, sombra, padding, variantes).
- `AppBottomSheet` (handle, safe area, teclado, drag, esquinas).
- `AppSectionHeader` (título, subtítulo, acción).
- `AppStatusPill` (estados de viaje con color + icono + texto, no solo color).
- `AppSkeleton` / `AppShimmer` (carga).
- `AppAsyncState` (loading/empty/error/success con retry).
- `AppEmptyState` (icono/ilustración, título, descripción, CTA).
- `AppErrorCard` (mensaje + acción).
- `AppAvatar` (iniciales, borde, tamaño).
- `AppIconButton` (tooltip, semantics, touch target).
- `AppPageTransition` (fade + slide sutil).

Elimina duplicación: `LoadingWidget` y `EmptyStateWidget` deben ser la base de los estados, no código muerto.

---

# FASE 2 — Sistema de movimiento

Define tokens de motion y úsalos de forma consistente:

- `fast`: 150 ms, para feedback inmediato (press, hover, checkbox).
- `base`: 220 ms, para cambios de estado pequeños.
- `medium`: 300 ms, para transiciones de contenido.
- `slow`: 450 ms, para entrada de pantalla o éxito.
- Curvas: `easeOutCubic`, `easeInOutCubic`, spring suave para selección.
- Entrada escalonada de listas: 40–60 ms entre elementos, máximo 6–8 visibles.
- Skeleton shimmer: 1.2–1.6 s en loop, sutil.
- Transición de ruta: fade + desplazamiento de 12–16 px, 280 ms.
- Botón: scale 0.97 al presionar, 120 ms; háptica ligera en acciones primarias.
- OTP: shake horizontal de 300 ms + borde de error al fallar; check animado al verificar.
- Búsqueda: radar/pulso alrededor del punto de recogida, 2 s en loop, sin saturar.
- Timeline de viaje: línea y check que avanzan con `AnimatedContainer`/`TweenAnimationBuilder`.
- Nuevo viaje para conductor: pulso sutil en la tarjeta + háptica, sin alarmismo.
- Bottom sheets: `DraggableScrollableSheet` o animación de altura con curva suave.
- Mapa: pin que cae suavemente al elegir recogida; cámara animada al moverse el conductor; no reencuadrar en cada tick.

Reglas:

- Máximo 1–2 animaciones simultáneas por pantalla.
- No animes `blur`, `BackdropFilter` ni sombras grandes en listas largas.
- Respeta reduced motion: si está activo, reemplaza por cambios instantáneos o fades cortos.
- Ninguna animación debe retrasar una acción del usuario.

---

# FASE 3 — Rediseño pantalla por pantalla

Para cada pantalla: objetivo, estructura visual, jerarquía, estados, movimiento y accesibilidad. Mantén la funcionalidad y los providers actuales.

## 3.1 Splash

- Composición de marca: logo con reveal (scale 0.92→1 + fade, 600 ms), nombre y tagline con fade-up escalonado.
- Fondo con textura/patrón sutil derivado de la paleta, no un degradado genérico.
- Indicador de progreso discreto abajo.
- Coordina con el tiempo real de inicialización; evita un delay artificial de 2 s si la app ya está lista.

## 3.2 Login

- Estructura en dos zonas: marca + propuesta de valor + formulario.
- Input de correo con foco claro, validación inline y autofill.
- CTA principal con estado loading; secundario "Crear cuenta".
- Footer de confianza ("Taxi y camioneta en Macará").
- Entrada escalonada; error con `AnimatedSize` y mensaje claro.
- Teclado: scroll y `viewInsets` correctos.

## 3.3 Registro

- Agrupa en secciones: Datos personales, Contacto, Tipo de cuenta.
- Reemplaza el dropdown de rol por tarjetas seleccionables (Cliente / Conductor) con icono, descripción y check animado.
- Teléfono: selector de país + campo local, con hint claro y validación en vivo.
- Indicador de progreso del registro (paso 1 de 2: correo; paso 2: celular).
- CTA sticky al final, con estado loading y errores inline.
- No cambies la lógica de `register`.

## 3.4 OTP correo y celular

- Cajas de 6 dígitos con foco animado, escala y relleno.
- Auto-advance, pegado de código y `autofillHints` (ya existe).
- Error: shake + borde rojo + mensaje; éxito: check animado antes de navegar.
- Reenvío con countdown circular o barra, no solo texto.
- Microcopy: "Enviamos un código a…" y opción de cambiar correo/teléfono.
- Mantén `Semantics` y añade anuncio de error.

## 3.5 Inicio del cliente

- Mapa a pantalla completa como protagonista.
- Header flotante: marca + avatar/perfil.
- Tarjeta flotante de destino con búsqueda clara y CTA.
- Hoja inferior arrastrable con: punto de recogida, destino, estado de GPS y CTA "Solicitar transporte".
- Pin de recogida animado y botón de centrar ubicación.
- Si hay viaje activo, banner "Tienes un viaje en curso" con acceso directo.
- Estados de permiso/GPS con tarjeta explicativa y acciones (Abrir ajustes, Reintentar), sin saltos de layout.
- Evita offsets fijos: usa `LayoutBuilder`, `SafeArea` y `DraggableScrollableSheet`.

## 3.6 Selección de vehículo

- Tarjetas grandes con icono/ilustración, nombre, descripción y selección animada (borde, check, ligera escala).
- Jerarquía: tipo de vehículo primero, destino después.
- CTA sticky con resumen de lo seleccionado.
- Estado sin GPS: bloqueo claro con acción, no un texto suelto.
- Mantén `VehicleType` y el flujo actual.

## 3.7 Búsqueda de conductor

- Fondo de mapa real si está configurado; si no, placeholder honesto con patrón de marca (no `MapPreview` camuflado).
- Radar/pulso alrededor de la recogida, animación suave.
- Título "Buscando conductor…", tiempo transcurrido y texto de reassurance.
- Botón cancelar visible y con confirmación si el viaje ya fue aceptado.
- Transición clara a seguimiento cuando llega la aceptación (fade/slide + posible shared element del vehículo).
- Estado de error con retry.

## 3.8 Seguimiento

- Mapa + hoja inferior arrastrable con:
  - Estado del viaje (pill + timeline animada: aceptado → en camino → llegó → completado).
  - Tarjeta del conductor: avatar/iniciales, nombre, placa, tipo de vehículo, teléfono si existe.
  - Acciones contextuales: llamar (si hay teléfono), cancelar (si aplica), completar/volver.
  - Mensaje de éxito al completar (sheet o diálogo) con CTA.
- Marcadores personalizados: recogida y conductor; anima la cámara sin marear.
- No muestres datos que no existan (rating, ETA, tarifa).
- Estados de espera y error con skeletons.

## 3.9 Panel del conductor

- Hero de disponibilidad: estado online/offline, switch grande, explicación breve y feedback animado.
- Si no está aprobado o no tiene vehículo: estado bloqueante claro con CTA de contacto.
- Solicitudes cercanas: tarjetas con tipo, distancia, hora, destino y acciones Aceptar/Ocultar; entrada escalonada y pulso sutil en la más reciente.
- Viaje activo: hoja/tarjeta prioritaria con cliente, recogida, destino, timeline y botón de avance de estado.
- Actividad: servicios y calificación solo si existen datos reales; si no, estado vacío honesto.
- Feedback háptico al aceptar y al cambiar de estado.
- No mezcles "solicitudes" y "viaje activo" en la misma lista sin jerarquía.

## 3.10 Perfil y configuración

- Header con avatar/iniciales, nombre, correo, rol y badge de verificación.
- Secciones agrupadas: Cuenta, Seguridad, Apariencia, Sesión.
- Selector de tema con animación y preview.
- Acción destructiva "Cerrar sesión" con confirmación y estilo diferenciado.
- Estados de edición de teléfono con diálogo cuidado y validación inline.

## 3.11 Aprobación pendiente / cuenta no soportada

- Composición centrada con icono/ilustración, título, explicación y pasos del proceso de aprobación.
- CTA de contacto/soporte y opción de cerrar sesión.
- Animación de entrada suave; nada de pantallas frías y vacías.

## 3.12 Estados globales

- Skeleton para listas y tarjetas.
- Empty state con icono/ilustración, título, descripción y CTA.
- Error state con mensaje humano y botón Reintentar.
- SnackBars con icono, acción y duración adecuada; no para errores críticos.
- Confirmaciones para acciones destructivas.

---

# FASE 4 — Responsive, dark mode y accesibilidad

## Responsive

- Diseña desde 320 dp de ancho; prueba 360, 390, 412, tablet y web.
- Formularios: ancho máximo ~480; contenido ~720; centrado en pantallas grandes.
- Usa `LayoutBuilder`, `SafeArea`, `MediaQuery.viewInsets` y `FittedBox` cuando haga falta.
- Evita overflow con teclado abierto, text scaling y landscape.
- Mapas: overlays que no tapen el pin ni el botón de acción; hojas que se adapten.

## Dark mode

- Cero `Colors.white` en superficies; usa `colorScheme.surface`, `surfaceContainer*` y tokens.
- Verifica contraste de textos, bordes, sombras, chips, mapas y markers.
- Ajusta el estilo del mapa oscuro y los marcadores.
- Captura pantallas en claro y oscuro para comparar.

## Accesibilidad

- Touch targets ≥ 48×48.
- Contraste ≥ 4.5:1 en texto normal y ≥ 3:1 en texto grande/iconos.
- `Semantics` en botones de icono, estados de viaje, mapa y errores.
- No dependas solo del color: añade icono/texto.
- Soporta text scale 1.3 y 2.0 sin cortes; usa wrapping/scroll.
- Foco visible y orden de tabulación lógico.
- Respeta reduced motion y navegación accesible.
- Háptica opcional y sutil; no en cada toque.

---

# FASE 5 — Calidad y entrega

- `flutter analyze` sin issues.
- `flutter test` en verde; agrega widget tests para estados clave (login error, OTP error, búsqueda, tracking, conductor sin vehículo).
- Verifica 60 fps en las animaciones; usa `const`, `RepaintBoundary` y `AnimatedBuilder` donde aplique.
- No recompongas el mapa en cada cambio de estado.
- Actualiza `docs/design_system.md` con tokens, tipografía, motion y componentes.
- Entrega una lista de capturas recomendadas: login, registro, OTP, inicio cliente, búsqueda, seguimiento, conductor, perfil, en claro y oscuro.

## Criterios de aceptación

1. `docs/ui_ux_audit.md` completo, con evidencia y priorización.
2. Paleta y logo intactos; identidad visual coherente en todas las pantallas.
3. Cero superficies/colores hardcodeados en `presentation` (salvo estilos de mapa justificados).
4. Light y dark mode equivalentes y legibles.
5. Todas las pantallas tienen estados de carga, vacío, error y éxito cuando aplique.
6. Movimiento consistente, con propósito y respetando reduced motion.
7. Sin overflow a 320 dp, con teclado abierto ni con text scale 1.3.
8. Accesibilidad básica cubierta (semántica, contraste, touch targets, foco).
9. `flutter analyze` limpio y `flutter test` en verde.
10. Ninguna regresión funcional en autenticación, viajes, aceptación, estados, ubicación ni notificaciones.

## Protocolo de trabajo

1. Ejecuta la Fase 0 y entrega la auditoría; **no modifiques código todavía**.
2. Espera confirmación y luego implementa en este orden: tokens/tema → componentes base → motion → pantallas → responsive/dark/accessibility → QA.
3. Después de cada bloque ejecuta `flutter analyze` y corrige.
4. Haz cambios pequeños y revisables; no reescribas páginas completas si puedes refactorizar por partes.
5. Si una mejora estética requiere cambiar lógica, datos o rutas, detente y pregunta.
6. Al final entrega: archivos creados/modificados, decisiones de diseño, resultados de analyze/test y pendientes.

## Qué NO hacer

- No cambiar la paleta ni el logo.
- No agregar degradados, glassmorphism o sombras exageradas solo porque se ven modernos.
- No llenar la app de animaciones ni de texto decorativo.
- No inventar tarifas, ETA, ratings ni estadísticas.
- No reemplazar el mapa real por un dibujo.
- No cambiar providers, Supabase, RLS, autenticación ni el flujo de viajes.
- No introducir paquetes sin justificación.
- No dejar `TODO`, `print` ni estilos duplicados.
