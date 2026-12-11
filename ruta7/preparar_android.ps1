$ErrorActionPreference = "Stop"

Write-Host "Preparando plataformas nativas de Macara Movilidad..." -ForegroundColor Green

if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
    Write-Host "No se encontro Flutter en PATH. Instala Flutter y vuelve a intentarlo." -ForegroundColor Red
    exit 1
}

flutter create --platforms=android --org com.macaratech --project-name macara_movilidad .
flutter pub get

Write-Host "Listo. Ejecuta: flutter run" -ForegroundColor Green
