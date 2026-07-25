# Guía de Despliegue en Coolify

Este proyecto ya está totalmente preparado para ser desplegado en **Coolify** utilizando **Docker Compose**.

---

## Archivos Creados para el Despliegue

1. **[Dockerfile](file:///Users/miguel/Documents/Proyectos/pascohistoria/Dockerfile)**: Multi-stage build de Flutter Web compilado a release y servido por Nginx Alpine.
2. **[nginx.conf](file:///Users/miguel/Documents/Proyectos/pascohistoria/nginx.conf)**: Configuración optimizada para Nginx con soporte de SPA Routing y caché de recursos.
3. **[docker-compose.yml](file:///Users/miguel/Documents/Proyectos/pascohistoria/docker-compose.yml)**: Orquestación completa de los 3 servicios:
   - **`db`**: PostgreSQL 16
   - **`backend`**: Django REST Framework (Gunicorn + Migraciones automáticas + Seed Data)
   - **`frontend`**: Flutter Web Nginx
4. **[.dockerignore](file:///Users/miguel/Documents/Proyectos/pascohistoria/.dockerignore)**: Excluye archivos locales pesados para acelerar la compilación.

---

## Pasos para desplegar en Coolify

### Paso 1: Subir tus cambios a tu repositorio Git (GitHub/GitLab)
```bash
git add .
git commit -m "Preparar proyecto para despliegue en Coolify"
git push origin main
```

---

### Paso 2: Crear el Proyecto en Coolify
1. Abre tu panel de **Coolify**.
2. Ve a **Projects** `->` Selecciona tu proyecto o crea uno nuevo `->` **Environment (production)**.
3. Haz clic en **+ Add Resource** y selecciona **Docker Compose**.
4. Selecciona tu proveedor de Git (GitHub/GitLab) y elige el repositorio `pascohistoria`.
5. Coolify detectará automáticamente el archivo `docker-compose.yml`.

---

### Paso 3: Configurar Dominios en Coolify

En la pestaña de **Configuration / Domains** de cada servicio en Coolify:

* **Frontend (`frontend`)**:
  * Dominio: `http://app.TU_IP_VPS.sslip.io` (o `https://pasco.duckdns.org`)
* **Backend (`backend`)**:
  * Dominio: `http://api.TU_IP_VPS.sslip.io` (o `https://pasco-api.duckdns.org`)
  * Puerto interno: `8000`

---

### Paso 4: Variables de Entorno en Coolify

En la sección de **Environment Variables** de tu servicio en Coolify, puedes configurar:

```env
POSTGRES_DB=pasco_db
POSTGRES_USER=pasco_user
POSTGRES_PASSWORD=tu_contrasena_segura_aqui

DJANGO_SECRET_KEY=tu_secret_key_de_produccion
DJANGO_DEBUG=False
ALLOWED_HOSTS=*

# URL pública que consumirá Flutter para la API
API_URL=http://api.TU_IP_VPS.sslip.io/api
```

---

### Paso 5: Desplegar!
Haz clic en **Deploy** en Coolify. 
Coolify compilará el backend, la base de datos PostgreSQL y el frontend compilado en Nginx, dejándote la aplicación totalmente pública en tu VPS.
