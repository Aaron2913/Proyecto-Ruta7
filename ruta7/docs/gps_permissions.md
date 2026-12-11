# Permisos GPS

Android solicita `ACCESS_FINE_LOCATION` y `ACCESS_COARSE_LOCATION`.

No se solicita ubicación en segundo plano. iOS usa `NSLocationWhenInUseUsageDescription` y no declara Always mientras no exista seguimiento en segundo plano.

La aplicación distingue GPS desactivado, permiso denegado y permiso denegado permanentemente, y ofrece abrir la configuración correspondiente.
