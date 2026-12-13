# Auditoría UI/UX de RUTA 7 MACARÁ

**Fase:** 0 — auditoría, sin cambios de código
**Fecha:** 2026-12-13

## Alcance y método

Se revisaron las rutas, las páginas y widgets de `presentation`, el tema, los tokens compartidos, los componentes base y las pruebas de widgets. Las referencias enlazan a la línea observada en el código actual.

Esta auditoría es estática. No se hicieron capturas en dispositivos, pruebas a 320 dp, pruebas con escalado de texto, mediciones de contraste ni perfilado de FPS. Los posibles overflows y el contraste real deben verificarse visualmente durante QA. No se asigna P0 sin evidencia de un bloqueo reproducible.

La app ya utiliza OpenStreetMap en Chrome; Android e iOS conservan Google Maps. La pantalla de búsqueda aún usa un mapa dibujado estático.

## 1. Inventario de pantallas y estados

| Pantalla / ruta | Rol y propósito | Estados que ya existen | Qué se siente incompleto |
|---|---|---|---|
| Splash — `/splash` ([ruta](../lib/core/router/app_router.dart#L85)) | Entrada común. | Logo e indicador de carga. | La navegación se decide con un `Future.delayed` de 2 s, no por el estado real de inicialización ([splash](../lib/features/auth/presentation/pages/splash_page.dart#L17)). Sin transición de marca ni estado de error. |
| Inicio de sesión — `/login` ([ruta](../lib/core/router/app_router.dart#L89)) | Personas no autenticadas. | Carga, aviso de Supabase sin configurar y error de autenticación; formulario desplazable con ancho máximo ([login](../lib/features/auth/presentation/pages/login_page.dart#L42), [estados](../lib/features/auth/presentation/pages/login_page.dart#L72)). | No hay estado offline propio; los errores no se asocian al campo mediante validación inline. El botón no incorpora su propio estado de carga. |
| Registro — `/register` ([ruta](../lib/core/router/app_router.dart#L93)) | Nuevas cuentas de cliente o conductor. | Validación de nombre/correo/rol, configuración pendiente, carga, error y navegación tras enviar ([registro](../lib/features/auth/presentation/pages/register_page.dart#L38), [rol](../lib/features/auth/presentation/pages/register_page.dart#L129)). | El tipo de cuenta es un dropdown, no una selección visual explicativa. No hay estado offline diferenciado. |
| OTP de correo — `/auth/email-otp` ([ruta](../lib/core/router/app_router.dart#L97)) | Confirmación de correo o inicio de sesión. | Carga, mensaje de error, código de seis dígitos, temporizador y reenvío ([email OTP](../lib/features/auth/presentation/pages/email_otp_page.dart#L31), [error](../lib/features/auth/presentation/pages/email_otp_page.dart#L115)). | El error no cambia el campo OTP; no hay autoverificación al completar el código ni una acción clara para corregir el correo. |
| OTP de celular — `/auth/phone-otp` ([ruta](../lib/core/router/app_router.dart#L101)) | Verificación posterior del teléfono. | Carga, error, temporizador y reenvío ([phone OTP](../lib/features/auth/presentation/pages/phone_otp_page.dart#L30), [error](../lib/features/auth/presentation/pages/phone_otp_page.dart#L111)). | Si se abrió desde perfil, la acción disponible para abandonar el flujo es “Cerrar sesión”, no volver al perfil ([phone OTP](../lib/features/auth/presentation/pages/phone_otp_page.dart#L141)). |
| Aprobación — `/driver/approval` ([ruta](../lib/core/router/app_router.dart#L105)) | Conductores pendientes o rechazados. | Distingue pendiente de rechazado y ofrece acceso a perfil/cierre de sesión ([aprobación](../lib/features/auth/presentation/pages/pending_approval_page.dart#L15)). | “Comunícate con soporte” no tiene acción o canal de contacto ([texto](../lib/features/auth/presentation/pages/pending_approval_page.dart#L62)). No presenta carga ni explicación de pasos siguientes. |
| Cuenta no soportada — `/auth/unavailable` ([ruta](../lib/core/router/app_router.dart#L109)) | Cuenta admin, fuera del móvil. | Explica que la administración usa el panel web y permite cerrar sesión ([cuenta](../lib/features/auth/presentation/pages/unsupported_account_page.dart#L23)). | Pantalla estática; no ofrece enlace al panel ni soporte. |
| Inicio cliente — `/client/home` ([ruta](../lib/core/router/app_router.dart#L113)) | Cliente elige destino y punto de recogida. | Mapa, carga/error GPS, reintento, acceso a ajustes, error de viaje y CTA desactivado sin GPS válido ([cliente](../lib/features/client_home/presentation/pages/client_home_page.dart#L169), [CTA](../lib/features/client_home/presentation/pages/client_home_page.dart#L223)). Restaura un viaje activo al entrar ([restauración](../lib/features/client_home/presentation/pages/client_home_page.dart#L32)). | La restauración no tiene estado visual propio. Hoja inferior y controles usan superficies blancas; el mapa tiene posiciones fijas. El campo de destino indica que es opcional, sin búsqueda o autocompletado. |
| Selección de vehículo — `/ride/select` ([ruta](../lib/core/router/app_router.dart#L117)) | Cliente selecciona taxi/camioneta y confirma. | Selección animada, carga al enviar, bloqueo sin ubicación válida y error en SnackBar ([selección](../lib/features/ride_request/presentation/pages/vehicle_selection_page.dart#L39), [CTA](../lib/features/ride_request/presentation/pages/vehicle_selection_page.dart#L124)). | El mensaje de GPS solo aparece cuando `location == null`; si hay una ubicación guardada pero deja de ser utilizable, el botón puede quedar desactivado sin explicación ([condición](../lib/features/ride_request/presentation/pages/vehicle_selection_page.dart#L130), [criterio de ubicación](../lib/features/location/presentation/providers/location_provider.dart#L31)). |
| Búsqueda — `/ride/searching/:rideId` ([ruta](../lib/core/router/app_router.dart#L124)) | Cliente espera aceptación y puede cancelar. | Suscripción al estado, avance a seguimiento, cancelación y mensaje de error ([escucha](../lib/features/ride_request/presentation/pages/request_search_page.dart#L32)). | El fondo es siempre `MapPreview`, incluso cuando hay OSM real disponible en Chrome ([mapa](../lib/features/ride_request/presentation/pages/request_search_page.dart#L53)). Error no ofrece reintento; carga y error no siempre se distinguen con una acción. |
| Seguimiento — `/ride/tracking/:rideId` ([ruta](../lib/core/router/app_router.dart#L130)) | Cliente observa viaje, conductor y estado. | Carga de solicitud, estados del viaje, ubicación del conductor, cancelación permitida y servicio completado ([seguimiento](../lib/features/tracking/presentation/pages/tracking_page.dart#L91), [acciones](../lib/features/tracking/presentation/pages/tracking_page.dart#L293)). | Si la solicitud todavía no está cargada, aparece un mapa dibujado; en móvil también hay fallback dibujado sin Google Maps ([fallback](../lib/features/tracking/presentation/pages/tracking_page.dart#L110), [fallback móvil](../lib/features/tracking/presentation/pages/tracking_page.dart#L148)). El estado de espera conserva el spinner incluso si hay error ([espera](../lib/features/tracking/presentation/pages/tracking_page.dart#L195)). |
| Panel conductor — `/driver/home` ([ruta](../lib/core/router/app_router.dart#L144)) | Conductor aprobado activa disponibilidad y atiende viajes. | Aprobación, carga, error, falta de vehículo, disponibilidad apagada, lista vacía, solicitudes y viaje activo ([estados](../lib/features/driver/presentation/pages/driver_home_page.dart#L201)). | Tiene más estados que otras pantallas, pero el viaje activo comparte el encabezado “Solicitudes cercanas”; la recogida se muestra como coordenadas crudas ([tarjeta](../lib/features/driver/presentation/pages/driver_home_page.dart#L349)). |
| Perfil y configuración — `/settings` ([ruta](../lib/core/router/app_router.dart#L148)) | Cuenta, teléfono, apariencia y sesión. | Número verificado/pendiente, solicitud de OTP, errores, selección de tema y cierre de sesión confirmado ([perfil](../lib/features/profile/presentation/pages/settings_page.dart#L119), [tema](../lib/features/profile/presentation/pages/settings_page.dart#L186)). | Se pueden cambiar/verificar teléfono, pero no nombre; las secciones de cuenta, seguridad, apariencia y sesión no tienen agrupación visual fuerte. |

No se encontró un estado offline específico por pantalla. Los errores de backend/GPS son los mecanismos generales de recuperación; no existe un patrón visual común para los estados asíncronos.

## 2. Rúbrica de evaluación

| Criterio | Nota | Evidencia y acción recomendada |
|---|---:|---|
| Jerarquía visual | 3/5 | Hay títulos y CTA claros en cliente/vehículo; el panel del conductor mezcla viaje activo con solicitudes. Separar visualmente acción principal y contexto ([cliente](../lib/features/client_home/presentation/pages/client_home_page.dart#L223), [conductor](../lib/features/driver/presentation/pages/driver_home_page.dart#L197)). |
| Consistencia | 2/5 | Cada pantalla define paddings, radios, colores y estilos en línea; normalizar primero botones, superficies, errores y estados. |
| Tipografía | 2/5 | Hay pesos `w800/w900` y escalas locales; la timeline llega a 9 px ([timeline](../lib/features/tracking/presentation/pages/tracking_page.dart#L442)). Definir escala y validar text scaling. |
| Espaciado y ritmo | 2/5 | Existe escala de espaciado, pero se usan valores directos y offsets del mapa; adoptar tokens y revisar densidad ([tokens](../lib/core/theme/app_spacing.dart#L1), [mapa](../lib/features/location/presentation/widgets/real_location_map.dart#L210)). |
| Uso de tokens | 1/5 | `AppSpacing`, `AppRadius` y `AppTextStyles` aparecen definidos, pero la búsqueda de referencias en `lib/` no encontró usos fuera de sus declaraciones ([spacing](../lib/core/theme/app_spacing.dart#L1), [radius](../lib/core/theme/app_radius.dart#L3), [texto](../lib/core/theme/app_text_styles.dart#L5)). |
| Movimiento | 1/5 | La animación explícita de selección es un `AnimatedContainer`; el splash usa un retraso fijo y no hay transiciones de ruta definidas ([vehículo](../lib/features/ride_request/presentation/pages/vehicle_selection_page.dart#L165), [splash](../lib/features/auth/presentation/pages/splash_page.dart#L17)). |
| Estados | 3/5 | Auth y conductor cubren varios estados; búsqueda/seguimiento carecen de recuperación uniforme y retry ([búsqueda](../lib/features/ride_request/presentation/pages/request_search_page.dart#L83), [seguimiento](../lib/features/tracking/presentation/pages/tracking_page.dart#L195)). |
| Accesibilidad | 2/5 | `Semantics` está explícito en el campo OTP, pero la mayoría de pantallas no tiene semántica de estado propia; el botón de perfil del mapa mide 46×46 ([OTP](../lib/features/auth/presentation/widgets/otp_code_field.dart#L55), [botón](../lib/features/client_home/presentation/pages/client_home_page.dart#L267)). |
| Responsive | 2/5 | Login sí tiene scroll y ancho máximo; el mapa usa `bottom: 310/370` y varias hojas no tienen layout adaptable ([login](../lib/features/auth/presentation/pages/login_page.dart#L42), [mapa](../lib/features/location/presentation/widgets/real_location_map.dart#L210)). |
| Dark mode | 2/5 | Hay temas light/dark, pero superficies blancas hardcodeadas en flujos principales y el mapa OSM mantiene tiles claros ([tema](../lib/core/theme/app_theme.dart#L6), [cliente](../lib/features/client_home/presentation/pages/client_home_page.dart#L101), [seguimiento](../lib/features/tracking/presentation/pages/tracking_page.dart#L172)). |
| Rendimiento | 3/5 | La lectura estática no muestra un problema grave confirmado. Hay mapas y listas reactivas; medir rebuilds y FPS en dispositivos reales antes de optimizar. |
| Microcopy | 3/5 | El español es directo en auth y cliente; persisten errores genéricos, texto de soporte sin acción y coordenadas crudas para conductores ([soporte](../lib/features/auth/presentation/pages/pending_approval_page.dart#L62), [coordenadas](../lib/features/driver/presentation/pages/driver_home_page.dart#L349)). |

## 3. Hallazgos priorizados

No se confirma ningún P0 por lectura estática. Los siguientes P1 afectan coherencia, comprensión o recuperación, pero requieren pruebas visuales para medir su alcance real.

| ID | Severidad | Pantalla/archivo | Hallazgo | Evidencia | Impacto | Recomendación |
|---|---|---|---|---|---|---|
| UI-01 | P1 | Cliente, búsqueda, seguimiento, selección y conductor | Superficies blancas y colores de texto claros están escritos directamente en widgets. En tema oscuro varias tarjetas/hojas permanecen blancas, con contraste y apariencia disparejos. | [cliente](../lib/features/client_home/presentation/pages/client_home_page.dart#L101), [selección](../lib/features/ride_request/presentation/pages/vehicle_selection_page.dart#L169), [búsqueda](../lib/features/ride_request/presentation/pages/request_search_page.dart#L75), [seguimiento](../lib/features/tracking/presentation/pages/tracking_page.dart#L172), [conductor](../lib/features/driver/presentation/pages/driver_home_page.dart#L295) | Dark mode no es equivalente entre pantallas. | Usar superficies y contenido del `ColorScheme`; validar en claro/oscuro con capturas. |
| UI-02 | P1 | Búsqueda y seguimiento | Se muestra un mapa de carreteras/agua dibujado, no un mapa real ni un placeholder que explique la limitación. La búsqueda lo usa siempre; seguimiento lo usa mientras carga o sin Google Maps nativo. | [MapPreview](../lib/core/widgets/map_preview.dart#L17), [búsqueda](../lib/features/ride_request/presentation/pages/request_search_page.dart#L53), [seguimiento](../lib/features/tracking/presentation/pages/tracking_page.dart#L110) | Puede inducir a creer que se muestra geografía real y rompe la continuidad con el mapa de selección. | Reutilizar el proveedor real donde corresponda; si no está disponible, presentar un estado explícito sin simular cartografía. |
| UI-03 | P1 | Búsqueda y seguimiento | Los errores no tienen recuperación consistente. Búsqueda no ofrece “Reintentar”; seguimiento conserva spinner cuando existe `errorMessage`. | [búsqueda](../lib/features/ride_request/presentation/pages/request_search_page.dart#L83), [espera de seguimiento](../lib/features/tracking/presentation/pages/tracking_page.dart#L195) | La persona no distingue espera de fallo y puede quedar sin siguiente paso claro. | Estados explícitos loading/error/success, con retry solo cuando la operación lo permita. |
| UI-04 | P1 | Inicio cliente / mapa | El centrado y la tarjeta de error usan offsets absolutos (`bottom: 310` y `370`), mientras la hoja inferior cambia con el contenido. | [offset de control](../lib/features/location/presentation/widgets/real_location_map.dart#L210), [offset de error](../lib/features/location/presentation/widgets/real_location_map.dart#L227) | Riesgo de solapamiento en pantallas bajas, landscape, con texto grande o cuando aparece error. | Posicionar overlays en relación con el layout/hoja; probar 320 dp, landscape y escalado de texto. |
| UI-05 | P1 | Sistema de diseño | Los tokens no se aplican y el tema define básicamente colores base, AppBar, inputs y botones; no normaliza tarjetas, diálogos, hojas, chips, switches o estados. | [tema claro](../lib/core/theme/app_theme.dart#L12), [tema oscuro](../lib/core/theme/app_theme.dart#L77), [tokens](../lib/core/theme/app_spacing.dart#L1) | Cada pantalla continúa creando estilos distintos y mantener coherencia será costoso. | Fase 1: completar tokens theme-aware y adoptarlos gradualmente en componentes comunes. |
| UI-06 | P1 | OTP, navegación y acciones iconográficas | La verificación telefónica iniciada desde perfil no ofrece volver/cancelar sin cerrar sesión. Solo el campo OTP tiene un `Semantics` explícito; el botón de perfil en el mapa no tiene tooltip y mide menos de 48 dp. | [cancelación OTP](../lib/features/auth/presentation/pages/phone_otp_page.dart#L141), [semántica OTP](../lib/features/auth/presentation/widgets/otp_code_field.dart#L55), [botón perfil](../lib/features/client_home/presentation/pages/client_home_page.dart#L267) | Acciones poco descubribles y flujo de salida innecesariamente destructivo; soporte incompleto para lector/foco. | Separar “Volver” de “Cerrar sesión”, etiquetar botones y usar targets de al menos 48×48 dp. |
| UI-07 | P2 | General | Hay escalas pequeñas y estilos inline por pantalla; el texto de 9 px en la timeline es especialmente difícil de leer. | [timeline](../lib/features/tracking/presentation/pages/tracking_page.dart#L442), [texto de conductor](../lib/features/driver/presentation/pages/driver_home_page.dart#L350) | Legibilidad y escalado de texto inconsistentes. | Definir escala tipográfica semántica y validar con text scale 1.3 y 2.0. |
| UI-08 | P2 | Carga, vacío y errores globales | `LoadingWidget`, `EmptyStateWidget`, `SecondaryButton` y `CustomTextField` están definidos, pero la búsqueda de usos en `lib/` encontró solo sus declaraciones. Las pantallas implementan loaders/errores por separado. | [LoadingWidget](../lib/core/widgets/loading_widget.dart#L5), [EmptyStateWidget](../lib/core/widgets/empty_state_widget.dart#L5), [SecondaryButton](../lib/core/widgets/secondary_button.dart#L5), [CustomTextField](../lib/core/widgets/custom_text_field.dart#L3) | Duplicación visual y oportunidad perdida de dar estados coherentes. | Convertir componentes comunes en la fuente de verdad y retirar duplicación solo al migrar cada pantalla. |
| UI-09 | P2 | Splash y movimiento | El splash espera siempre dos segundos; no hay movimiento de marca, éxito de OTP ni transición de páginas. La única animación explícita hallada es la selección de vehículo. | [splash](../lib/features/auth/presentation/pages/splash_page.dart#L17), [selección](../lib/features/ride_request/presentation/pages/vehicle_selection_page.dart#L165) | La app se siente estática y puede retrasar la entrada aunque ya esté lista. | Coordinar splash con inicialización real y añadir solo motion que comunique cambios; respetar reduced motion. |
| UI-10 | P2 | Panel conductor | Hay una jerarquía inicial de disponibilidad y se atienden estados de vehículo/viaje; sin embargo, el viaje activo ocupa la sección titulada “Solicitudes cercanas” y la recogida se expresa como latitud/longitud. | [sección y ramas](../lib/features/driver/presentation/pages/driver_home_page.dart#L197), [recogida](../lib/features/driver/presentation/pages/driver_home_page.dart#L349) | La tarea principal puede confundirse y las coordenadas no son una referencia práctica para el conductor. | Dar al viaje activo un bloque propio y una presentación orientada a la acción, sin inventar datos. |
| UI-11 | P2 | QA UI | Solo hay una prueba de widget, centrada en login sin Supabase; no se observan pruebas de estados visuales de OTP, búsqueda, seguimiento, conductor o dark mode. | [prueba de widget](../test/widget_test.dart#L6) | Las regresiones visuales y de estado no quedan cubiertas automáticamente. | Añadir pruebas focalizadas cuando se implementen mejoras, sin reemplazar pruebas manuales en dispositivos. |

## 4. Validación de hallazgos iniciales

| # | Hallazgo propuesto | Resultado de auditoría |
|---:|---|---|
| 1 | Tokens subutilizados. | **Confirmado.** `AppSpacing`, `AppRadius` y `AppTextStyles` no tienen referencias en `lib/` fuera de sus declaraciones. |
| 2 | Superficies blancas hardcodeadas. | **Confirmado.** Se encontraron en cliente, selección, búsqueda, seguimiento y conductor; ver UI-01. |
| 3 | `AppTextStyles` no es theme-aware. | **Confirmado.** Sus estilos son constantes con colores de `AppColors` del modo claro ([AppTextStyles](../lib/core/theme/app_text_styles.dart#L6)); además, actualmente no se usa. |
| 4 | Tema incompleto. | **Confirmado.** Light/dark no configuran las familias de tema listadas en el prompt ([tema](../lib/core/theme/app_theme.dart#L12)). |
| 5 | Movimiento casi inexistente. | **Confirmado.** Solo aparece un `AnimatedContainer` como animación explícita; no se definieron transiciones propias. |
| 6 | `MapPreview` es falso estático. | **Confirmado parcialmente.** Sigue siempre en búsqueda y en fallbacks de seguimiento; en Chrome, el mapa principal y el seguimiento cargado ya usan OSM. |
| 7 | Estados duplicados/manuales. | **Confirmado.** Los widgets de loading/vacío no se reutilizan en las pantallas revisadas. |
| 8 | Botones base mínimos. | **Confirmado parcialmente.** `PrimaryButton` acepta texto, callback e icono; el loading se resuelve en cada pantalla cambiando texto. `SecondaryButton` no se usa. |
| 9 | Layouts rígidos. | **Confirmado parcialmente.** Login tiene scroll y ancho máximo, pero el mapa mantiene offsets absolutos; otras páginas no definen adaptación explícita. |
| 10 | Tipografía plana y tamaños pequeños. | **Confirmado.** Hay numerosos estilos inline, pesos altos y textos de 9–12 px. |
| 11 | Iconografía mixta. | **Confirmado.** Se mezclan variantes `rounded`, `outlined` y estándar entre pantallas; no se ve una regla compartida. |
| 12 | Accesibilidad limitada. | **Confirmado parcialmente.** Semántica explícita concentrada en OTP; faltan labels/targets adecuados en algunas acciones de icono. |
| 13 | Pocas ilustraciones/assets. | **Confirmado.** `assets/` contiene el logo; los estados vacíos usan iconos y texto, sin ilustración. |
| 14 | Splash estático con delay. | **Confirmado.** Espera 2 s y después navega; no coordina ese delay con una transición de marca. |
| 15 | OTP sin feedback visual suficiente. | **Confirmado parcialmente.** Hay mensaje de error externo al campo, pero no borde de error, shake, autoverificación ni éxito animado. |
| 16 | Timeline pobre. | **Confirmado.** Usa iconos y etiquetas de 9 px, sin línea de progreso ni animación. |
| 17 | Conductor sin jerarquía laboral. | **Parcialmente confirmado.** Sí hay hero de disponibilidad y ramas para viaje activo/lista; el activo comparte sección y faltan datos accionables distintos de coordenadas. |
| 18 | Sin onboarding. | **Confirmado, prioridad baja.** No hay onboarding; el código no demuestra que haga falta para completar el flujo, por lo que no se recomienda añadirlo sin validación de producto. |

## 5. Conclusión de la auditoría

### Top 5 problemas de percepción

1. Modo oscuro inconsistente por superficies y estilos claros hardcodeados.
2. Sistema de diseño definido pero casi no utilizado; los estilos varían por pantalla.
3. Mapa ficticio en búsqueda y algunos estados de seguimiento.
4. Recuperación insuficiente ante errores de búsqueda/seguimiento y presentación ambigua de carga.
5. Layout del mapa con offsets y targets que requieren validación en pantallas pequeñas.

### Top 5 mejoras por impacto/esfuerzo

1. **Alto impacto / esfuerzo medio:** migrar superficies a tokens del tema y verificar pantallas light/dark.
2. **Alto impacto / esfuerzo medio:** sustituir los `MapPreview` por mapa real o placeholder explícito y consistente.
3. **Alto impacto / esfuerzo medio:** unificar estados async y definir acciones de retry donde sean válidas.
4. **Alto impacto / esfuerzo medio:** corregir estructura responsive de mapa/hojas y verificar 320 dp, landscape y teclado.
5. **Impacto medio / esfuerzo bajo:** normalizar tipografía, tooltips, semántica, tamaños táctiles y salida del OTP telefónico.

### Dirección visual propuesta

Mantener exactamente la paleta y el logo aprobados. Orientar la interfaz a una sensación de transporte local confiable: superficies cálidas derivadas de los tokens existentes, verde reservado para acciones/estados positivos, jerarquía tipográfica moderada, radios consistentes y sombras discretas. Priorizar información y acciones por contexto; usar motion corto solo para confirmar selección, transición de estado o continuidad del mapa. El tema oscuro debe tener equivalencia real, no solo cambiar el fondo de la página.

### Riesgos antes de rediseñar

- No alterar rutas, guards ni comportamiento de clientes, conductores pendientes y admins.
- Preservar el gesto de mover el mapa para elegir recogida y el botón de centrar GPS.
- No reconstruir o desplazar la cámara de tracking en cada actualización de ubicación.
- Mantener cancelación, aceptación, estados y disponibilidad en sus providers actuales.
- Asegurar que cambios de estilo no tapen CTAs, mensajes GPS ni controles de mapa.
- Verificar OTP, diálogos, teclado, lector de pantalla y temas con datos reales antes de cerrar cada fase.

**Cierre de Fase 0:** se entrega la auditoría solicitada. No se modificó código. Esperar confirmación antes de iniciar la Fase 1.
