# Línea blanca para ópticas

Copia del proyecto de Avante sin sus módulos exclusivos y con diseño propio.

## Marca
- `BRAND_NAME` (variable de entorno): nombre comercial que se ve en el panel, el sitio, tickets y reportes. Si no está: "Tu Óptica".
- `BRAND_EMAIL` (variable de entorno): correo de contacto del aviso de privacidad y los términos. Si no está: "contacto@tuoptica.mx".
- Dirección, teléfono y WhatsApp del sitio salen de la primera sucursal activa (Admin → Configuración → Sucursales).
- El logo del panel se sube desde Admin → Configuración (sin logo usa `static/images/marca-logo.png`).

## Quitado
- Clarito / Clarito+ (recepción, página pública, firmas, formatos, folios en Punto de venta).
- Administración de recepción (Clarito + Documentación).
- Convenios de empresa (Unison): paso "procedencia" del cuestionario, aviso de requisitos por WhatsApp, filtros/etiquetas en Laboratorio y fila de convenio en Nuevo examen.
- Las utilidades del bucket que usaba Guías quedaron en `handlers/bucket_helpers.go`.

## Tandas
- [x] Recepción: Citas, Consultas, Punto de venta, Ventas, Corte de caja, Plantillas, Comunicación, Configuración, Historial clínico.
      Tema: `static/css/receptionist/wl-theme.css` (se carga al final de cada página).
- [x] Admin: todas las secciones + inicio de sesión del panel.
      Tema: `static/css/admin/wl-theme.css`. Indicadores en píldora con anillo en todas las vistas que los tienen.
- [x] Optometría, Laboratorio, Inventario, Empleado (tema en `static/css/<rol>/wl-theme.css`).
      Plantillas base de orden de laboratorio, garantía e historia clínica sin datos de Avante.
- [x] Sitio público con diseño propio (solo el navbar se conserva): inicio, tienda, detalle, carrito, pago, probador virtual,
      blog y entrada, bolsa de trabajo y vacante, facturación, rastreo, agendar, ticket digital, aviso de privacidad, términos,
      iniciar sesión y registro. Base compartida: `static/css/partials/site.css` (tokens, botones, modal, ruta, parpadeo).
- [x] Panel del cliente (resumen, perfil, citas, pedidos, favoritos, configuración): tema `static/css/client/wl-theme.css`.

## Sucursales (configurables)
- Admin → Configuración → Sucursales: alta, edición, orden, activar/desactivar y baja (solo si nadie la usa).
- Tabla `sucursales` (se crea sola al arrancar con una "Matriz"; el SQL está en `db/migrate_sucursal.go`).
- Las usan: cuentas del equipo, vacantes (WhatsApp de "Postularme"), userbar, sitio público (Encuéntranos y pie de página) y la dirección de recolección de la tienda.

## Notas
- El escáner de Laboratorio acepta cualquier prefijo de pedido (el que se configure en Admin), no solo "AVT".
- `templates/pages/ajuste-publico.html` venía vacío en Avante; se dejó igual.
