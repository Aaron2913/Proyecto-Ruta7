# Arquitectura

Macará Movilidad utiliza Clean Architecture con tres capas:

- `domain`: entidades, contratos y casos de uso sin Flutter ni proveedores externos.
- `data`: modelos, datasources, repositorios y adaptadores Mock/Supabase.
- `presentation`: páginas, widgets y estados Riverpod.

El código compartido vive en `core`; la composición general vive en `app`.
