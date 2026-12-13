# Sistema de diseño

Los tokens y temas globales viven en `lib/core/theme`. Las pantallas deben
obtener colores y tipografía del tema activo en lugar de fijar estilos locales.

## Identidad y superficies

La paleta de marca se conserva en `app_colors.dart`: verde principal `#168447`,
verde oscuro `#123F2A`, verde suave `#E8F3EC`, fondo `#F7F9F7`, texto `#17251D`,
amarillo `#FFC928` y rojo `#E53935`. Las variantes oscuras también se definen
allí. `AppTheme.light` y `AppTheme.dark` exponen superficies, texto, bordes y
estados de componentes para cada modo.

## Espaciado, radios y elevación

- Espaciado: 4, 8, 12, 16, 20, 24, 32, 40 y 48 dp (`AppSpacing`).
- Radios: 8, 12, 16, 20, 28 dp y completo (`AppRadius`).
- Elevación: `none`, `soft`, `card`, `sheet` y `floating` (`AppElevation`).
- Sombras contextuales disponibles en `AppShadows`; deben ser suaves y respetar
  el modo de color activo.
- Iconos: 16, 20, 24, 28 y 32 dp. El objetivo táctil mínimo es 48 dp
  (`AppIconSizes`).

## Tipografía

`AppTheme` define las escalas Material para display, headline, title, body y
label, con variantes compactas para caption y overline. `AppTextStyles` ofrece
acceso al estilo correspondiente desde `BuildContext`, de modo que el color se
adapta al tema claro u oscuro.

## Movimiento

`AppMotion` centraliza duraciones de 150, 220, 300 y 450 ms, además de la
duración de presión (120 ms), transición de página (280 ms), shake (300 ms),
pulso de búsqueda (2 s) y separación de entrada (50 ms). Las curvas disponibles
son `easeOutCubic` y `easeInOutCubic`.

Usa `durationFor` para respetar la preferencia del sistema de reducir
movimiento. Las páginas usan fundido y desplazamiento vertical sutil; las
acciones primarias reducen escala al presionarse; OTP comunica errores con
movimiento y borde semántico; búsqueda y progreso de viaje animan cambios de
estado. Las listas de solicitudes escalonan como máximo sus primeros ocho
elementos y resaltan sutilmente la solicitud más reciente. La respuesta háptica
es ligera y solo se activa en Android/iOS; no se usa en web.

## Componentes Material

Tarjetas, hojas inferiores, diálogos, SnackBars, chips, switches, divisores,
indicadores de progreso, navegación, listas y botones usan los temas de
`AppTheme`. Las pantallas existentes se migrarán a estos tokens y componentes
en las siguientes fases, sin cambiar la lógica de negocio.
