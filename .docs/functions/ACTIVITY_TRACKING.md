# Funcionalidades de STAMIN: Seguimiento de Actividad Diaria (Podómetro)

Más allá de las sesiones de entrenamiento explícitas (carreras), STAMIN monitorea la actividad pasiva del usuario mediante un podómetro integrado que funciona en segundo plano.

## 1. Arquitectura del Podómetro

El sistema utiliza el sensor de pasos nativo del hardware (`Sensor.TYPE_STEP_COUNTER` en Android) a través del plugin `pedometer`. Este sensor es de ultra-bajo consumo y cuenta los pasos acumulados desde el último reinicio del dispositivo.

### A. Desafío del Sensor Acumulativo
El sensor nativo no retorna "pasos de hoy", sino "pasos totales desde el encendido". Para obtener los pasos diarios, STAMIN implementa una lógica de estado persistente:

1.  **DevicePedometerState (Estado del Dispositivo):**
    *   Almacena el valor del sensor al inicio del día (`stepsAtMidnightOffset`).
    *   Almacena el último valor conocido del sensor (`lastSensorValue`) para detectar reinicios.
    *   Almacena la fecha de la última actualización (`lastSavedDate`).

2.  **Cálculo de Pasos de Hoy:**
    > **Pasos Hoy =** Valor Actual del Sensor - Offset de Medianoche

### B. Manejo de Eventos Críticos

El `ActivityRepositoryImpl` maneja automáticamente:

*   **Cambio de Día (Medianoche):** Cuando el sensor reporta un evento y la fecha difiere de `lastSavedDate`, se finaliza el registro del día anterior, se guarda en el historial (`DailyActivityModel`) y se resetea el contador para el nuevo día.
*   **Reinicio del Dispositivo:** Si el valor del sensor es *menor* que el último guardado (`event.steps < lastSensorValue`), se asume un reinicio del teléfono. El offset se recalibra para no perder los pasos ya contados ese día.

## 2. Persistencia y Privacidad

*   **Offline-First:** Todos los datos se procesan y almacenan localmente en `ObjectBox`.
*   **Privacidad:** Los datos del podómetro no salen del dispositivo.
*   **Historial:** Se mantiene un registro histórico de `DailyStepRecord` accesible para visualización de tendencias semanales o mensuales.

## 3. Integración en UI

El componente `PixelStepCounter` en la pantalla principal muestra los pasos en tiempo real:

*   **Iconografía Dinámica:** Cambia según el nivel de actividad (Sedentario -> Caminata -> Fuego/Meta alcanzada).
*   **Estilo Pixel Art:** Alineado con la estética general de la aplicación.
