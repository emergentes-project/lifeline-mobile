# Registro de trazabilidad y validación médica

## Fuentes

El paquete `lifeline_post_sismo` versión 1.0.0 contiene 31 fuentes y 13 fichas.
Cada fuente conserva institución, título, URL, edición cuando está publicada y
fecha de consulta (`retrieved_at`). El catálogo fue revisado técnicamente el 29
de noviembre de 2026. Las respuestas sincronizadas incluyen una copia de estos
datos para que su procedencia no dependa de una versión futura del paquete.

## Revisión clínica

Estado: **pendiente de firma de un profesional de salud identificado**.

No se registra una aprobación clínica ficticia. Para cerrar la revisión se debe
anotar nombre, colegiatura o credencial, rol, fecha, versión revisada, hallazgos y
decisión (aprobada, aprobada con observaciones o rechazada). Un cambio de fichas,
reglas de seguridad o fuentes requiere una nueva revisión y una nueva versión.

| Campo | Valor |
|---|---|
| Paquete | lifeline_post_sismo 1.0.0 |
| Revisor | Pendiente |
| Credencial | Pendiente |
| Fecha de revisión clínica | Pendiente |
| Decisión | Pendiente |

## Escenarios de validación automatizada

1. Caso con evidencia literal suficiente: solo se muestran fichas y ramas
   respaldadas por el relato; se conservan fuentes y prioridad preliminar.
2. Relato vacío o información insuficiente: no se generan instrucciones y la
   solicitud de apoyo profesional puede guardarse y enviarse.
3. Modelo ausente, error de inferencia o respuesta inválida: se usa el estado
   `FAILED`, sin inventar indicaciones, y se mantiene disponible el apoyo.
4. Señal grave (no responde, no respira normalmente o sangrado intenso): se
   prioriza ayuda profesional y no se oculta la urgencia.
5. Fotografía sin relato suficiente: no se infiere diagnóstico, conciencia,
   respiración, causa ni síntomas no visibles.
6. Fuente incompleta o identificador inexistente: el paquete se rechaza al
   cargar y no se usa para orientar.
7. Texto ampliado y pantalla estrecha: formularios, advertencias y acciones se
   mantienen navegables sin desbordes.

Las pruebas que cubren estos escenarios están en `test/consultation_flow_test.dart`,
`test/medical_knowledge_test.dart`, `test/consultation_sync_test.dart` y
`test/navigation_accessibility_test.dart`.
