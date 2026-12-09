# Cámara de Comercio La Maná

Sitio web institucional de la **Cámara de Comercio del Cantón La Maná** (Cotopaxi, Ecuador), fundada en 1994.
Presenta la institución, un directorio de empresas afiliadas y un formulario de contacto y afiliación.

> Proyecto estático de un solo archivo (`index.html`): sin build, sin dependencias, listo para desplegar.

## Módulos

| Sección | Qué incluye |
|---|---|
| **Inicio** | Portada, cifras clave, directorio, historia y línea de tiempo, datos del cantón, estructura directiva, valores y respaldo institucional |
| **Empresas** | Directorio con búsqueda y filtros por categoría (estados de carga, error y sin resultados) |
| **Sobre Nosotros** | Historia, misión, visión, impacto, valores, pilares, derechos y obligaciones de los socios, preguntas frecuentes |
| **Contacto** | Formulario con validación, datos de contacto, horario, redes y mapa |
| **Legal** | Política de privacidad y términos de uso |

## Características

- Identidad visual basada en el logo de la Cámara (azul, rojo y dorado) sobre fondo blanco.
- Respaldo institucional de la **Universidad Técnica de Cotopaxi, Extensión La Maná**.
- Efecto *liquid glass* en los formularios y filtros.
- Spinner de carga con el logo de la UTC y animación de pulso.
- Cursor rubí 3D con efecto de seguimiento (solo con mouse; se desactiva en pantallas táctiles).
- Transiciones suaves al pasar el cursor y al cambiar de sección; respeta `prefers-reduced-motion`.
- Navegación por hash (`#inicio`, `#empresas`, `#nosotros`, `#contacto`), responsive y accesible (foco visible, etiquetas ARIA).
- Logos embebidos en el HTML: no depende de servidores de imágenes. Los originales están en `assets/`.

## Estructura

```
.
├── index.html            # Sitio completo (HTML + CSS + JS)
├── config.js             # Claves públicas de Supabase y WhatsApp
├── netlify.toml          # Configuración de Netlify
├── assets/               # Logos originales (Cámara y UTC)
├── database/schema.sql   # Tablas, seguridad (RLS) y datos de ejemplo
└── README.md
```

## Ejecutar en local

```bash
npx serve .
```

## Puesta en marcha: Supabase + Netlify

### 1. Base de datos (Supabase)
1. Crea un proyecto en [supabase.com](https://supabase.com).
2. Abre **SQL Editor → New query**, pega el contenido de `database/schema.sql` y pulsa **Run**.
3. En **Project Settings → API** copia la **Project URL** y la clave **anon / publishable**.
4. Pégalas en `config.js`:
   ```js
   window.APP_CONFIG = { supabaseUrl: "https://xxxx.supabase.co", supabaseKey: "tu-clave-anon", whatsapp: "593980874890" };
   ```

La clave anon es pública por diseño: la seguridad la da Row Level Security (el público solo lee empresas activas y envía mensajes; no puede leer los mensajes). **Nunca** uses la clave `service_role` en el sitio.

### 2. Hosting (Netlify)
1. En [app.netlify.com](https://app.netlify.com): **Add new site → Import an existing project → GitHub** y elige este repositorio.
2. Rama de producción: `main`. Build command: vacío. Publish directory: `.`
3. **Deploy**.

### 3. Flujo de trabajo: probar antes de publicar
- `main` = producción (sitio público).
- `develop` = pruebas. En Netlify: **Site configuration → Build & deploy → Branches and deploy contexts → Branch deploys → Let me add individual branches** y agrega `develop`. Tendrá su propia URL: `https://develop--NOMBRE-DEL-SITIO.netlify.app`.

```bash
git checkout develop            # trabajar en pruebas
# ...reemplazar archivos...
git add . && git commit -m "describe el cambio" && git push
# abrir la URL de develop y revisar. Si todo está bien:
git checkout main && git merge develop && git push   # publica en producción
```

### Datos
- **Empresas:** tabla `companies` (Supabase → Table Editor). Cambia `active` a `false` para ocultar una.
- **Mensajes de contacto:** tabla `contact_messages` (solo visibles para ti en el panel de Supabase).
- Sin `supabaseUrl` en `config.js`, el sitio usa datos de ejemplo y el formulario abre WhatsApp.

## Personalización

- **Empresas:** edita la tabla `companies` en Supabase.
- **Contacto y horario:** busca "Av. 19 de Mayo", el teléfono y el correo en `index.html`.
- **Colores:** variables CSS al inicio de `<style>` (`--green`, `--red`, `--gold`, `--ink`).

## Pendientes

- [ ] Cargar el directorio real de empresas afiliadas.
- [ ] Unificar la fecha de fundación (el contenido original menciona 1 de septiembre, 30 de septiembre y 26 de octubre de 1994).
- [ ] Revisar nombres de la directiva fundadora y de la estructura actual.
- [ ] Sustituir los textos de privacidad y términos por los oficiales.
- [ ] Crear el proyecto de Supabase y completar `config.js`.
- [ ] Agregar la sección de testimonios.

## Contenido y marcas

Los logos de la Cámara de Comercio y de la Universidad Técnica de Cotopaxi pertenecen a sus respectivas instituciones.

## Mantenimiento

Repositorio mantenido por [digitalassets-AI](https://github.com/digitalassets-AI).
# Camara-de-Comercio
# Camara-de-Comercio
