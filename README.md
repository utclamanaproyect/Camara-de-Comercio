# Cámara de Comercio La Maná

Sitio institucional y directorio empresarial de la Cámara de Comercio del Cantón La Maná, Cotopaxi, Ecuador.

## Componentes

- `index.html`: sitio público, directorio de empresas, información institucional y formularios.
- `admin.html`: panel para que usuarios autorizados administren empresas e información del sitio.
- `config.js`: URL de Supabase, clave pública `publishable` y teléfono de WhatsApp.
- `supabase/migrations/`: cambios versionados de tablas, políticas, permisos y contenido inicial.
- `netlify.toml`: publicación estática desde la carpeta raíz.
- `assets/`: imágenes y recursos del sitio.

No hay un proceso de compilación: Netlify publica los archivos tal como están.

## Acceso y seguridad

- El sitio principal debe estar disponible sin iniciar sesión.
- El panel `/admin.html` autentica a sus usuarios con Supabase Auth y comprueba que estén autorizados en `public.admin_users`.
- La clave `sb_publishable_...` de `config.js` es pública por diseño; las políticas RLS de Supabase limitan lo que puede hacer cada usuario.
- Nunca guardar en este repositorio contraseñas, tokens personales ni claves `service_role` o `sb_secret_...`.
- En Netlify, el proyecto debe tener el acceso del sitio en **Public** y finalizar la acción **Make public**. La autenticación del panel se controla por separado en Supabase.

## Ejecutar en local

Desde la carpeta del proyecto:

```bash
python3 -m http.server 8000
```

Abre `http://localhost:8000/` para el sitio y `http://localhost:8000/admin.html` para el panel. No uses `file://`: algunos enlaces y funciones de navegador requieren un servidor web.

## Supabase

La aplicación ya usa el proyecto Supabase `xawpkyvjdjkyibkulnew`. Las empresas y el contenido institucional se guardan directamente en la base de datos cuando un administrador los publica desde el panel. Esos cambios no requieren un `git push` ni un nuevo despliegue de Netlify.

### Acceso inicial del administrador

1. En Supabase, crea la cuenta en **Authentication → Users**.
2. Copia el UUID de la cuenta.
3. En **SQL Editor**, autoriza esa cuenta:

   ```sql
   insert into public.admin_users (user_id, display_name, role)
   values ('UUID-DEL-USUARIO', 'Administrador', 'admin');
   ```

Usa una cuenta distinta por cada persona administradora. No compartas contraseñas por GitHub.

### Cambios de base de datos

Los cambios a tablas, políticas o funciones van en archivos nuevos dentro de `supabase/migrations/`, con un nombre que comience con fecha y hora. Las migraciones existentes ya se aplicaron al proyecto remoto:

- `20261214150000_business_directory_admin.sql`
- `20261214170000_editable_site_content.sql`
- `20261214180000_grant_rls_table_access.sql`

Después de revisar una migración nueva, aplícala al proyecto vinculado con:

```bash
npx supabase db push --remote
```

No vuelvas a ejecutar `database/schema.sql` en producción: se conserva como referencia del esquema anterior. Evita cambiar el esquema directamente en el SQL Editor; registra los cambios como migraciones para que Git y la base de datos no se desincronicen.

## GitHub y Netlify

Conecta el proyecto existente de Netlify al repositorio desde **Project configuration → Developer settings → Continuous deployment → Repository → Link repository**. Selecciona GitHub y la rama de producción. Configura:

- **Build command:** vacío.
- **Publish directory:** `.` (carpeta raíz).

Una vez conectado, cada `git push` a la rama de producción genera un nuevo despliegue. Netlify también puede generar una vista previa para una rama de trabajo si se habilitan los *branch deploys* o las vistas previas de cambios.

### Subir esta versión en una rama nueva

La carpeta de trabajo no necesariamente es un clon del repositorio. Si GitHub ya tiene la primera versión, clona el repositorio en otra carpeta y copia allí los archivos actualizados de este proyecto, sin copiar `node_modules/` ni `supabase/.temp/`. Luego, desde la carpeta clonada:

```bash
git switch -c feature/panel-administracion
git add README.md .gitignore admin.html index.html config.js netlify.toml assets supabase
git commit -m "Actualiza el panel y el contenido institucional"
git push -u origin feature/panel-administracion
```

Revisa esa rama y abre un *pull request* hacia la rama de producción cuando esté lista. Al integrar el cambio, Netlify desplegará la nueva versión si está conectado al repositorio. Cambia `feature/panel-administracion` si la Cámara usa otro nombre de rama.

Un `git push` despliega el sitio; no aplica por sí solo migraciones de base de datos. Para esta configuración, aplica las migraciones nuevas con Supabase CLI después de revisarlas. No automatices migraciones contra producción hasta tener un flujo de aprobación.

## Estructura de datos

- `companies`: fichas del directorio; solo las activas y publicadas aparecen en el sitio.
- `categories`: categorías empresariales.
- `company_photos`: imágenes asociadas a empresas.
- `site_content`: textos, imágenes y secciones institucionales editables.
- `admin_users`: cuentas autorizadas para administrar.
- `contact_messages` y `membership_applications`: solicitudes recibidas mediante los formularios.

Las imágenes públicas se guardan en el bucket `company-photos`. No subas documentos privados de afiliación a ese bucket.

## Revisión antes de publicar

- Confirma que el sitio abre sin iniciar sesión y que `/admin.html` solicita credenciales.
- Verifica que la cuenta administradora figure en `admin_users`.
- Revisa el contenido institucional y reemplaza textos o cifras provisionales por información oficial.
- Confirma que los datos y las fotos de las empresas tengan autorización para publicación.
