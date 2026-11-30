# Validación móvil

## Sincronización

Las consultas pendientes se intentan enviar al guardar, recuperar conectividad, volver a primer plano y abrir la aplicación. Mientras está activa hay revisiones periódicas. El acceso bloqueado o una cuenta distinta no envían datos de otro usuario.

Cada consulta mantiene su UUID, clave de idempotencia y foto. Un fallo de red o una respuesta perdida se reintenta con esos mismos identificadores; un cierre de sesión no elimina pendientes. Hay una sola sincronización simultánea por propietario. Los fallos transitorios tienen espera progresiva persistida; un reintento manual puede adelantarla.

El seguimiento consulta únicamente los recibos autorizados de la cuenta o sesión invitada correspondiente. Conserva la última actualización local y evita reemplazarla por una respuesta anterior. La confirmación del envío y el estado de atención se muestran por separado. Solicitar ayuda sigue siendo posible cuando falla la orientación de IA, conservando esa condición en el envío.

El coordinador no ejecuta sincronización continua cuando Android ha terminado el proceso. Los pendientes se recuperan al abrir de nuevo la app.

## Avisos locales

Al guardar una solicitud de apoyo pendiente, la app muestra «Consulta guardada. Envío pendiente». Cuando existe un recibo del backend y el estado de envío pasa a confirmado, muestra «Envío confirmado». El historial de avisos se conserva en almacenamiento seguro con una clave por UUID y transición. Los callbacks simultáneos se serializan y los reintentos conservan identificadores estables de notificación.

Los avisos se generan en el teléfono. La sincronización y el seguimiento siguen usando la API del gateway cuando hay conexión. Un aviso local no adelanta el estado de atención médica. Android conserva el permiso POST_NOTIFICATIONS.

## Compilar e instalar

```powershell
flutter test
flutter analyze
flutter build apk --release
```

El APK usa el gateway HTTPS `lifeline-broker-bf52ef8b.canadacentral.cloudapp.azure.com` e incluye el modelo local. La compilación de esta revisión utiliza únicamente avisos locales y funciona sin configuración Google Services ni credenciales privadas de mensajería. Para el emulador de desarrollo se puede indicar `--dart-define=API_BASE_URL=http://10.0.2.2:8080`.

Instalar como actualización sobre la app existente y conservar la misma firma. No desinstalar una app con pendientes. Si Android informa de una firma incompatible, detener la instalación y recuperar la clave de firma de la versión instalada. La configuración actual del proyecto firma la variante release con la clave debug existente del equipo; debe sustituirse por una clave de distribución estable en una publicación futura coordinada.

## Comprobaciones con teléfono

1. Crear una consulta sin red, cerrar y volver a abrir: permanece pendiente con los mismos datos.
2. Recuperar internet: pasa a confirmada sin pulsar enviar y aparece un solo caso.
3. Repetir el intento durante una conexión inestable: no aparecen casos duplicados.
4. Cerrar sesión/cambiar de cuenta: conservar pendientes y mostrar únicamente los autorizados.
5. Ciudadano e invitado: verificar cambios de asignación, atención y cierre; abrir sin red y conservar la última información.
6. Guardar una solicitud sin conexión y comprobar el aviso local de pendiente. Recuperar la red y esperar el recibo del backend para comprobar el aviso confirmado.
7. Repetir callbacks, reintentos y reaperturas. Cada transición debe producir un solo aviso.
8. Denegar notificaciones. La confirmación visible y el seguimiento deben seguir funcionando.

## Entrega sin Firebase

La versi�n 1.0.4+5 conserva las correcciones del perfil m�dico de main.
El APK incluye Gemma y los avisos locales; no necesita google-services.json.
Instalar como actualizaci�n, conservando la firma y los datos locales.
