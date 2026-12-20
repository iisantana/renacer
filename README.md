# Renacer

Aplicación Android de entrenamiento con acompañamiento de una coach. Expo SDK 58, TypeScript y Supabase.

**Estado: Etapa 1 de 6. No está lista para producción.** Detalle en [Estado](#estado).

## Requisitos

- Node.js 22.13 o superior
- Una cuenta de [Supabase](https://supabase.com) y una de [Expo](https://expo.dev)
- Teléfono Android, o emulador de Android Studio

## Puesta en marcha (Windows, PowerShell)

```powershell
npm install
Copy-Item .env.example .env.local   # completa la URL y la clave publicable
npx expo run:android                # requiere Android Studio; o bien: npx expo start
```

Primero crea la base de datos: [docs/SUPABASE.md](docs/SUPABASE.md).

## Vista previa web

Cada cambio en `main` se publica en https://iisantana.github.io/renacer/ (requiere activar GitHub Pages con «GitHub Actions» como origen). Sirve para revisar el diseño; las funciones propias de Android se prueban con el APK.

## Comandos

| Comando             | Qué hace                                               |
| ------------------- | ------------------------------------------------------ |
| `npm run check`     | Tipos, lint y pruebas de la app                        |
| `npm run test:db`   | Migraciones y permisos en PostgreSQL (Linux, WSL o CI) |
| `npm run build:apk` | APK de prueba con EAS                                  |
| `npm run build:aab` | AAB para Google Play con EAS                           |

## Documentación

- [Planificación y arquitectura](docs/PLANIFICACION.md)
- [Configurar Supabase](docs/SUPABASE.md)
- [Generar APK y AAB, y publicar](docs/ANDROID.md)

El manual de la coach se escribe en la Etapa 3, junto con su panel.

## Estado

**Hecho y probado automáticamente**

- 11 migraciones, RLS en todas las tablas y 96 comprobaciones sobre PostgreSQL 16. `auth` y `storage` de Supabase se emularon.
- Base aplicada en el proyecto Supabase `renacer` (São Paulo) y comparada con la versión probada.
- Guías de la coach (por ejemplo, alimentación saludable) para todos sus clientes, solo los de pago o clientes elegidos. Por ahora solo en la base de datos; las pantallas llegan en las etapas 3 y 4.
- Catálogo inicial: 35 ejercicios con texto y 4 rutinas sugeridas. Sin imágenes ni videos.
- Registro, inicio de sesión, recuperación y navegación por rol. Probados en navegador con respuestas simuladas de Supabase.
- Tema claro y oscuro. El código de Android se empaqueta sin errores.

**Todavía sin probar**

- Registro e inicio de sesión desde la app contra el proyecto Supabase real, incluidos los correos.
- La instalación en un teléfono o emulador. No se ha generado ningún APK ni AAB.

**Pendiente conocido**

- Las pestañas de las etapas 2 y 3 indican que aún no están construidas.
- Faltan los términos de uso y la política de privacidad que el registro menciona. Son obligatorios antes de abrir la app a usuarios.
- Corregir series de un entrenamiento ya cerrado no recalcula los récords. Se resuelve en la Etapa 2.
