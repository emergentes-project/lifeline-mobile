# Tamaño, rendimiento y requisitos del dispositivo

Medición realizada el 29 de noviembre de 2026 en un Xiaomi 2303ERA42L con
Android 14, SoC MT6781, arquitectura arm64-v8a y 8 GB de RAM.

## Resultados medidos

| Métrica | Resultado |
|---|---:|
| APK release final | 2 833 849 909 bytes (2,64 GiB) |
| APK debug final instalado | 2 961 511 887 bytes (2,76 GiB) |
| Directorio instalado reportado por Android | 2 894 959 KiB (2,76 GiB) |
| Modelo Gemma incluido | 2 588 147 712 bytes (2,41 GiB) |
| Inicio en frío, tres ejecuciones | 3049 ms, 3021 ms, 3029 ms |
| Inicio en frío promedio | 3033 ms |
| Memoria en reposo después del inicio | 322 618 KiB PSS; 417 844 KiB RSS |

Los tiempos se obtuvieron con `am start -W` después de detener el proceso. La
memoria se obtuvo con `dumpsys meminfo`. El tamaño de descarga corresponde al
APK release final generado y el espacio instalado a `du` sobre el `codePath`
reportado por Android. Android conserva el modelo sin compresión para que el
runtime pueda mapearlo directamente. El APK release tiene SHA-256
`AF8EC9B2120F3FCD4438B08F2E101B9FD94FC305912B8D61024EF9F8ADB40606`.

## Requisitos del dispositivo

- Android 7.0 (API 24) o posterior; Android 12 o posterior recomendado.
- Procesador arm64-v8a; se recomienda un equipo de gama media con al menos ocho
  núcleos y soporte de 64 bits.
- 6 GB de RAM como mínimo; 8 GB recomendados para mantener margen durante la
  carga del modelo, cámara y transcripción.
- Al menos 6 GB libres antes de instalar. El APK ocupa 2,64 GiB y la instalación
  necesita espacio temporal adicional para descarga, verificación y reemplazo.
- Micrófono, cámara y ubicación son opcionales para el ingreso multimodal; la
  descripción escrita y la solicitud de apoyo siguen disponibles sin ellos.

## Evaluación y ajustes recomendados

El tiempo de inicio y el consumo en reposo son aceptables para el teléfono
medido, pero el tamaño del APK no es adecuado para distribución móvil habitual.
El 91 % del APK release corresponde al modelo. La siguiente optimización debe
separar el modelo del binario y descargarlo bajo demanda, con verificación de
hash, reanudación y aviso del espacio requerido. También conviene publicar por
ABI y ejecutar un benchmark de generación (tiempo al primer token, duración y
pico de memoria) en equipos de 6 GB y 8 GB antes de fijar el mínimo definitivo.
