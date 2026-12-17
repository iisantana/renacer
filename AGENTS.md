# Reglas del proyecto Renacer (Codex, Claude Code y otros agentes)

Lee `README.md` (estado) y `docs/PLANIFICACION.md` (alcance y decisiones) antes de cambiar código.

## Forma de trabajo

- Avanza por etapas. No empieces una sin cerrar la anterior y no elimines funciones existentes.
- Responde y escribe la interfaz en español de Chile, con trato de «tú».
- Nada de botones sin función ni datos simulados presentados como reales.
- No declares terminado algo que no probaste. Actualiza «Estado» en el README.
- Antes de terminar: `npm run check`, y `npm run test:db` si tocaste `supabase/`.

## Expo

- Las API cambian en cada SDK. Consulta `https://docs.expo.dev/versions/v58.0.0/`, no la memoria.
- Instala paquetes con `npx expo install`.
- Las rutas van en `src/app/`; la lógica de cada módulo, en `src/features/<módulo>/`.
- Usa los componentes de `src/components/ui` y los colores de `src/theme/tokens.ts`.

## Base de datos

- No edites una migración ya aplicada: crea otra.
- Toda tabla nueva lleva `enable row level security`, políticas y `grant` explícito. Sin `grant` no hay acceso.
- Toda función `security definer` fija `search_path = ''`, valida `auth.uid()` y recibe un `grant execute` explícito.
- Cada permiso nuevo necesita una prueba de que el acceso indebido falla.
- El cliente nunca escribe en `subscriptions`, `payments`, `personal_records` ni `user_roles`.

## Seguridad

- La clave secreta de Supabase solo existe en Edge Functions. Nunca en `EXPO_PUBLIC_*` ni en el repositorio.
- Antes de agregar un cobro, revisa la sección 7 de la planificación.
