# APK, AAB y Google Play

## Preparar EAS (una vez)

```powershell
npx eas-cli login
npx eas-cli init
```

`init` entrega un identificador. Como la configuración es dinámica, guárdalo en `EAS_PROJECT_ID` dentro de `.env.local` y también en las variables de EAS.

## APK para probar

```powershell
npx eas-cli build -p android --profile preview
```

Al terminar entrega un enlace y un código QR. En el teléfono, permite instalar aplicaciones desde el navegador.

En la primera compilación, EAS ofrece crear la clave de firma. Acéptalo y descarga un respaldo con `npx eas-cli credentials`.

## AAB para Google Play

```powershell
npx eas-cli build -p android --profile production
```

Hazlo al cerrar la Etapa 5. El número de versión interno aumenta solo.

## Publicar

1. Crea la cuenta en Google Play Console y verifica tu identidad.
2. Crea la aplicación y acepta Play App Signing.
3. Completa la ficha: icono de 512 px, imagen de 1024 × 500, capturas y descripción.
4. Completa las declaraciones: privacidad, seguridad de los datos, salud, clasificación de contenido y público objetivo.
5. Entrega un enlace web para solicitar la eliminación de la cuenta, además de la opción dentro de la app.
6. Entrega a Google una cuenta de prueba para la revisión.
7. Sube el primer AAB a **Prueba interna**.
8. Si tu cuenta es personal y posterior al 13 de noviembre de 2023, haz una **prueba cerrada** con al menos 12 personas inscritas durante 14 días seguidos. Después solicita el acceso a producción.

Requisitos oficiales: [pruebas](https://support.google.com/googleplay/android-developer/answer/14151465) y [nivel de API](https://developer.android.com/google/play/requirements/target-sdk). Revísalos otra vez antes de publicar.
