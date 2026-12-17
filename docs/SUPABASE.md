# Configurar Supabase

## 1. Crear el proyecto

1. Entra a supabase.com y crea un proyecto. Para Chile, elige la región São Paulo.
2. Guarda la contraseña de la base de datos en un gestor de contraseñas.

## 2. Aplicar las migraciones

```powershell
npx supabase login
npx supabase link --project-ref TU_REFERENCIA
npx supabase db push
npx supabase gen types typescript --linked | Out-File -Encoding utf8 src/lib/database.types.ts
```

`db push` no ejecuta `seed.sql`. Ese archivo crea cuentas con contraseña conocida y es solo para desarrollo local con Docker: `npx supabase start` y luego `npx supabase db reset`.

Después de generar los tipos, ejecuta `npm run typecheck`.

## 3. Autenticación

En **Authentication → URL Configuration**:

- Site URL: `renacer://`
- Redirect URLs: `renacer://reset-password` y `renacer://login`

En **Authentication → Sign In / Providers → Email**, activa la confirmación de correo y fija 10 caracteres como mínimo.

El correo incluido en Supabase es solo para pruebas y tiene un límite bajo. Configura un SMTP propio antes de invitar usuarios.

## 4. Conectar la app

En **Project Settings → API Keys**, copia la URL y la clave **publicable** a `.env.local`. La app rechaza una clave secreta.

Para las compilaciones en la nube, crea las mismas dos variables en EAS para los ambientes `development`, `preview` y `production`.

## 5. Crear la cuenta de la coach

La coach se registra en la app y confirma su correo. Luego ejecuta en **SQL Editor**, con su correo y nombre:

```sql
with coach as (select id from auth.users where email = 'CORREO_DE_LA_COACH'),
roles as (
  insert into public.user_roles (user_id, role)
  select id, r from coach cross join unnest(array['trainer', 'admin']) r
  on conflict do nothing)
insert into public.trainer_profiles (id, display_name)
select id, 'NOMBRE VISIBLE' from coach on conflict (id) do nothing;
```

Debe cerrar sesión y volver a entrar para ver su panel.

## 6. Comprobación

- **Advisors → Security** no debería mostrar errores de RLS.
- Crea dos cuentas normales y confirma que ninguna ve datos de la otra.
