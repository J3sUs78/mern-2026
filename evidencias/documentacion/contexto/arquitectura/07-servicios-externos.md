# Arquitectura — Servicios externos

## Cloudinary (imágenes)

- Config: `CLOUDINARY_NAME`, `CLOUD_API_KEY`, `CLOUD_API_SECRET` (`server/config.js`).
- Utilidad: `server/utils/cloudinary.js` — `uploadImage(path)` con `folder: 'replit'` → devuelve `secure_url`.
- Flujo de subida:
  1. `express-fileupload` en `POST/PUT /api/products` (`server/routes/product.routes.js`): `useTempFiles: true`, `tempFileDir: './uploads'`, **límite 2 MB** con `abortOnLimit: true`.
  2. El controlador sube el temporal a Cloudinary y luego hace `fs.unlink` del archivo temporal.
  3. Solo se guarda la URL en `tb_products.image_url`.
- Eliminación: al desactivar producto (`product.controller.js:564`) deriva el `public_id` con `split('/').pop().split('.')[0]` → **omite la subcarpeta `replit/`**, por lo que probablemente no borre la imagen real (ver `deuda-tecnica.md`).
- La carpeta `uploads/` local es solo temporal; no debe versionarse (está en `.gitignore`).

## Gmail / Nodemailer (correos)

- Config: `EMAIL_USER` + `EMAIL_PASS` (cuenta Gmail emisora y contraseña de aplicación; no es la contraseña normal de la cuenta). Se cargan desde `.env` al iniciar el backend; reiniciar el proceso tras cambiarlas.
- Servicio centralizado: `server/utils/emailService.js` — transporter Gmail con 5 funciones:

| Función | Uso |
|---|---|
| `sendVerificationEmail(email, username, verifyUrl)` | Enlace de verificación de email (registro de cliente, token 24 h) |
| `sendRecoveryEmail(email, resetUrl)` | Enlace de recuperación de contraseña |
| `sendOrderStatusEmail({...})` | Cambios de estado de pedido: plantilla HTML con color por estado, tabla de productos (Solicitado/Aprobado/Entregado), tabla de reservas (con traducción de estados de booking) y departamento |
| `sendBookingReminder({...})` | Recordatorio "Faltan X horas" antes del servicio |
| `sendGenericOrderEmail({...})` | Mensaje libre con header de color (usado por `notifyStaff`) |

- Colores/asuntos por estado: Solicitada (azul), Aprobada (verde), Rechazada/Cancelada (rojo), Entregada (celeste), En confirmación (ámbar).
- El remitente (`from`) es `EMAIL_USER`; destinatario del correo al cliente es el email de `tb_users` para el usuario dueño del pedido.
- `notifyStaff` consulta usuarios activos en `tb_users` por IDs de rol y excluye al actor. Por eso las direcciones internas dependen de los datos de usuarios de esa base; `admin@example.com` y `revisor@example.com` son emails de ejemplo del SQL inicial, no destinatarios configurados por Gmail.
- **Interpretación de entrega:** el log de éxito indica que Nodemailer obtuvo respuesta positiva de Gmail SMTP e incluye `messageId`/destinatarios aceptados. Eso no confirma llegada a Inbox: Gmail puede clasificar el mensaje como Spam. Revisar Spam y Enviados y verificar que la dirección destinataria en BD sea la esperada. Para dominios propios, SPF/DKIM ayudan a la entregabilidad.
- **Aislamiento de fallos:** `emailService.js` registra código/mensaje y propaga errores de envío; los controladores y `notifyStaff` los capturan para que una notificación fallida no deshaga una operación de negocio ya confirmada. WhatsApp conserva su intento independiente en notificaciones de pedidos y recordatorios.

## WhatsApp Business Cloud API (Meta)

- Servicio: `server/utils/whatsappService.js`, usa `POST /{PHONE_NUMBER_ID}/messages` con una plantilla UTILITY aprobada.
- Variables: `WHATSAPP_ACCESS_TOKEN`, `WHATSAPP_PHONE_NUMBER_ID`, `WHATSAPP_TEMPLATE_NAME`, `WHATSAPP_TEMPLATE_LANGUAGE`, `WHATSAPP_API_VERSION`.
- La plantilla configurada debe llamarse `studio_order_update` (o coincidir con `WHATSAPP_TEMPLATE_NAME`) y tener cuatro variables de cuerpo: nombre, número de pedido, estado/tipo de aviso y detalle.
- Solo se envía a cuentas con `whatsapp_opt_in = 1` y celular válido. Email y WhatsApp fallan independientemente; un error de Meta no revierte la operación.
- **Limitación en el registro:** el checkbox de consentimiento aparece en `RegisterClientPage`, pero el payload omite `whatsapp_opt_in` porque esa línea está comentada. Los nuevos clientes no pueden otorgar consentimiento desde ese formulario hasta reactivar el envío del campo; la columna y el soporte backend sí existen.
- Eventos al cliente: estado del pedido y recordatorios de reservas de 24 h y 2 h. Los avisos internos al personal continúan por correo.
- Para mensajes proactivos fuera de la ventana de atención, Meta requiere una plantilla aprobada. Crear en WhatsApp Manager una plantilla UTILITY en español con este cuerpo recomendado: `Hola {{1}}, actualizamos el pedido #{{2}}. Estado: {{3}}. {{4}}`.
- Esta integración necesita un WhatsApp Business Account, número registrado, token de acceso y la plantilla aprobada en Meta; el código no puede enviar hasta que estén configurados.

## Notificaciones "in-app"

- No hay tabla de notificaciones: se generan en memoria por request (`server/controllers/notification.controller.js`) y se persisten solo los "leídas" en `localStorage` del navegador (`notif.read.<userId>`).
- Detalle en `funcionalidades/09-notificaciones-y-correo.md`.

## Recordatorios programados

- `server/utils/reminders.js` → `startReminderScheduler()` llamado al arrancar el servidor: intervalo de 1 minuto, envía recordatorios 24 h y 2 h antes de reservas `Reservada`.
- Idempotencia vía `tb_booking_reminders` (clave única `(id_booking, reminder_offset_hours)` + precarga en `Set`).

## Variables de entorno asociadas

Ver `.env.example`: Cloudinary, Gmail y las variables `WHATSAPP_*`. Nunca commitear `.env` ni tokens.
