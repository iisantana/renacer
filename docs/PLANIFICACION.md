# Renacer: planificación y arquitectura

Versión 1 · 17 de diciembre de 2026 · Etapa 1

«Renacer» es el nombre elegido. Antes de publicar hay que revisar si está disponible como marca (INAPI) y en Google Play. El identificador `cl.renacer.app` no se puede cambiar después de la primera publicación.

## 1. Análisis del proyecto

Son dos productos que comparten datos: un registro de entrenamiento gratuito y una herramienta de trabajo para la coach. El gratuito debe funcionar bien solo, porque de ahí salen los clientes Premium.

Tres puntos del encargo cambian el diseño:

- **Premium no es un rol.** Es una suscripción que vence. Los roles son `user`, `trainer` y `admin`; el nivel se calcula en el servidor en cada consulta. Así, un pago vencido corta el acceso aunque falle una tarea automática.
- **La edad y los pesos no se guardan en el perfil.** Se guarda la fecha de nacimiento, y el peso inicial y el actual salen de las mediciones. Así no hay dos valores que se contradigan.
- **Editar una rutina crea una versión.** Lo publicado no se puede modificar, y cada entrenamiento apunta a la versión con que se hizo.

## 2. Arquitectura

| Capa          | Elección                                                | Motivo                                                                                |
| ------------- | ------------------------------------------------------- | ------------------------------------------------------------------------------------- |
| App           | Expo SDK 58, React Native 0.88, TypeScript, Expo Router | SDK 58 apunta a Android 16 (API 36), el mínimo que Google Play exige hoy              |
| Estilos       | Tokens propios y componentes con `StyleSheet`           | Alternativa a NativeWind: tema claro y oscuro con tipos, sin otro paso de compilación |
| Datos remotos | TanStack Query y supabase-js                            | Caché, reintentos y estados de carga uniformes                                        |
| Datos locales | SQLite (Etapa 2)                                        | Guarda cada serie aunque el gimnasio no tenga señal                                   |
| Sesión        | SecureStore, por trozos                                 | Cifrada con Android Keystore; una sesión supera el tamaño recomendado por valor       |
| Servidor      | Supabase: PostgreSQL, Auth, Storage, Edge Functions     | Permisos en la base de datos, no en la app                                            |
| Gráficos      | Basados en `react-native-svg` (Etapa 2)                 | Recharts es para web y no funciona en React Native                                    |

**Regla central:** el teléfono no es de confianza. La app decide qué pantalla mostrar; la base de datos decide qué dato entregar. Pagos, récords, reservas y publicación de rutinas pasan por funciones del servidor.

## 3. Modelo de datos

Hay 40 tablas en ocho grupos. Incluye las 27 entidades pedidas.

| Grupo         | Tablas                                                                                                            |
| ------------- | ----------------------------------------------------------------------------------------------------------------- |
| Identidad     | profiles, roles, user_roles, user_preferences, user_consents, user_equipment                                      |
| Coach         | trainer_profiles, trainer_clients, client_evaluations, coach_guides, coach_guide_recipients                       |
| Ejercicios    | exercises, muscle_groups, equipment, exercise_secondary_muscles, exercise_equipment, exercise_favorites           |
| Rutinas       | routines, routine_versions, routine_days, routine_exercises                                                       |
| Entrenamiento | workouts, workout_exercises, workout_sets, personal_records, workout_feedback, body_measurements, progress_photos |
| Pagos         | subscription_plans, subscriptions, payments, payment_events                                                       |
| Agenda        | trainer_availability, trainer_time_off, appointments                                                              |
| Comunicación  | conversations, messages, notifications, push_tokens, audit_log                                                    |

Garantías que da la propia base de datos:

- Dos reservas no pueden cruzarse, ni siquiera si llegan al mismo tiempo.
- Una persona no puede tener dos entrenamientos abiertos.
- La coach solo ve clientes con vínculo activo, y el vínculo lo acepta el cliente.
- Una foto se ve solo si su dueño la compartió, y deja de verse al terminar el vínculo.
- Medidas y fotos exigen un consentimiento vigente.
- Un ejercicio no acepta imagen o video sin licencia declarada.
- Cada guía de la coach la ven solo los clientes que ella elige: todos sus clientes, los que tienen un plan con guías vigente o clientes puntuales. Al vencer el plan, las guías de pago dejan de verse.

## 4. Navegación

- **Sin sesión:** Bienvenida → Registro o Inicio de sesión → Recuperación de contraseña.
- **Usuario (5 pestañas):** Inicio, Rutinas, Ejercicios, Progreso y Perfil.
- **Coach (5 pestañas):** Inicio, Clientes, Rutinas, Agenda y Cuenta.

| Pantalla pedida                                   | Dónde queda                               |
| ------------------------------------------------- | ----------------------------------------- |
| Entrenamiento activo                              | Pantalla completa, desde Inicio o Rutinas |
| Historial y Estadísticas                          | Dentro de Progreso                        |
| Detalle del ejercicio                             | Desde Ejercicios o una rutina             |
| Planes, Agenda, Chat y Notificaciones             | Desde Inicio y Perfil                     |
| Configuración inicial                             | Después del primer ingreso                |
| Seguimiento, asignar y editar rutina (coach)      | Dentro de la ficha del cliente            |
| Suscripciones, biblioteca y configuración (coach) | Desde Cuenta                              |

## 5. Módulos

| Módulo               | Responsabilidad                                                                     | Etapa |
| -------------------- | ----------------------------------------------------------------------------------- | ----- |
| auth                 | Registro, sesión, recuperación, consentimientos                                     | 1 y 2 |
| profile              | Perfil, preferencias, eliminación de cuenta                                         | 2     |
| exercises            | Biblioteca, filtros, favoritos, administración                                      | 2     |
| routines             | Editor, versiones, sugeridas                                                        | 2     |
| workout              | Sesión activa, temporizador, sincronización                                         | 2     |
| progress             | Historial, récords, medidas, gráficos                                               | 2     |
| coach                | Clientes, asignación, seguimiento, evaluaciones                                     | 3     |
| guides               | Guías de la coach (alimentación saludable, hábitos, recuperación) con portada y PDF | 3 y 4 |
| calendar             | Disponibilidad y reservas                                                           | 3 y 4 |
| billing              | Planes, compras, validación en servidor                                             | 4     |
| chat y notifications | Mensajes y avisos push                                                              | 4     |

## 6. Estructura de carpetas

```
src/app/          Rutas: (auth), (client), (coach)
src/features/     Un directorio por módulo: consultas, reglas y componentes propios
src/components/   Componentes compartidos; ui/ contiene los básicos
src/theme/        Colores, tipografía, espaciado, tema claro y oscuro
src/lib/          Supabase, variables de entorno, almacenamiento
supabase/         Migraciones, datos de prueba y pruebas SQL
docs/             Documentación
```

## 7. Pagos: la decisión más importante

La política de Google Play separa los casos, y Mercado Pago no sirve para todos:

| Qué se vende                                | Cobro en la app            |
| ------------------------------------------- | -------------------------- |
| Sesión en vivo, uno a uno, sin grabación    | Se puede usar Mercado Pago |
| Suscripción a funciones o contenido digital | Debe usar Google Play      |
| Paquete mixto, más digital que presencial   | Debe usar Google Play      |

Premium (rutina personalizada, videos, chat) queda en la zona donde conviene asumir Google Play. Premium Plus mezcla ambas cosas.

**Propuesta:** suscripciones por Google Play y sesiones sueltas por Mercado Pago. Cada plan guarda su medio de cobro, así que se puede cambiar sin rehacer la base. La app tampoco puede llevar al usuario a pagar una suscripción digital por fuera. Es nuestra lectura de la política: hay que confirmarla con soporte de Google Play antes de la Etapa 4.

Fuente: [Política de pagos de Google Play](https://support.google.com/googleplay/android-developer/answer/10281818?hl=en)

## 8. Riesgos

| Riesgo                         | Efecto                                                                | Medida                                                                 |
| ------------------------------ | --------------------------------------------------------------------- | ---------------------------------------------------------------------- |
| Cobro mal clasificado          | Rechazo o suspensión en Google Play                                   | Definir el medio por plan y consultar a Google                         |
| Sin señal en el gimnasio       | Series perdidas                                                       | Guardar primero en el teléfono y sincronizar después                   |
| Ley 21.719 de datos personales | Multas; salud es dato sensible                                        | Consentimiento separado y revocable, borrado de cuenta, revisión legal |
| Guías de alimentación          | Un plan de dieta individual corresponde a un profesional de nutrición | Presentarlas como orientación general, con aviso visible               |
| Videos sin licencia            | Reclamos y retiro                                                     | Grabar con la coach; licencia obligatoria en la base                   |
| Prueba cerrada de Google       | 14 días extra como mínimo                                             | Reclutar 12 personas desde la Etapa 4                                  |
| Costo de video en Supabase     | Gasto que crece con el uso                                            | Videos cortos comprimidos; medir antes de escalar                      |
| Alcance muy grande             | Proyecto sin terminar                                                 | Publicar primero el núcleo gratuito                                    |

La Ley 21.719 fija su vigencia en el 1 de diciembre de 2026. Había un proyecto para postergarla a 2027 y no encontramos confirmación de que se haya publicado. Conviene tratarla como vigente y verificarlo con un abogado.

## 9. Plan de desarrollo

Estimación para una persona con dedicación parcial, unas 15 horas semanales. Se ajusta al terminar la Etapa 2, cuando exista una velocidad real.

| Etapa              | Duración estimada | Se cierra cuando                                                |
| ------------------ | ----------------- | --------------------------------------------------------------- |
| 1. Arquitectura    | 1 a 2 semanas     | El proyecto corre en un teléfono conectado a Supabase           |
| 2. Núcleo gratuito | 6 a 8 semanas     | Se completa un entrenamiento sin internet y luego se sincroniza |
| 3. Coach           | 4 a 6 semanas     | La coach asigna una rutina sin ayuda                            |
| 4. Premium         | 4 a 6 semanas     | Un pago de prueba activa el plan desde el servidor              |
| 5. Calidad         | 2 a 3 semanas     | No quedan errores críticos en 3 modelos de teléfono             |
| 6. Publicación     | 3 a 4 semanas     | Google aprueba el acceso a producción                           |

Total: entre 20 y 29 semanas.

## 10. Para versiones futuras

- Registro de entrenadores externos y pagos a cada uno.
- Versión para iPhone.
- Reloj, Health Connect y sensores.
- Videollamada integrada. Al inicio basta un enlace externo.
- Recomendaciones automáticas de carga.
- Adjuntos en el chat, nutrición y funciones sociales.

## 11. Identidad visual

- **Logo:** un sol que nace sobre una mancuerna, en degradado de amarillo a naranja. Está dibujado en vector (`src/components/brand`), así que se ve nítido en el icono, la pantalla de inicio y la app.
- **Lema:** «Coaching • Entrenamiento • Hábitos» y «Un nuevo comienzo, desde adentro».
- **Colores:** azul noche `#0D1220` de fondo; naranja `#FF8A3D` y ámbar `#FFB648` en degradado como acento, con un resplandor cálido en los bordes de la pantalla.
- **Superficies:** tarjetas oscuras translúcidas con bordes finos y esquinas de 20 dp.
- **Tipografía:** Montserrat en títulos y cifras; Figtree en textos.
- **Uso con las manos cansadas:** botones principales de 56 dp. Los contrastes de texto cumplen WCAG AA en ambos temas y se prueban automáticamente.

## 12. Decisiones pendientes

1. Disponibilidad legal del nombre «Renacer» e identificador del paquete.
2. Medio de cobro de Premium y Premium Plus.
3. Precios. Los del archivo de prueba son solo ejemplos.
4. Edad mínima. Se fijó en 18 años para no tratar datos de salud de menores.
5. Quién graba los videos y quién valida la técnica de los 35 ejercicios iniciales.
