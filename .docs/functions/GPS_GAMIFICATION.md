# Funcionalidades de STAMIN: GPS y Gamificación

Este documento detalla dos de los pilares fundamentales de STAMIN: el sistema de rastreo GPS (Tracking) y el sistema de recompensas y progresión (Gamificación).

## 1. Tracking: Rastreo GPS y Territorio

El sistema de rastreo es el corazón de la aplicación, permitiendo registrar rutas, calcular métricas en tiempo real y visualizar el espacio conquistado.

### A. Registro de Ruta

1.  **Tecnología:** Utilizamos la librería `geolocator` para acceder al modulo GPS del dispositivo.
2.  **Flujo:**
    *   **Inicio:** El usuario presiona "Iniciar Carrera". Se solicita permiso y se comienza a escuchar el stream de posiciones GPS.
    *   **Proceso:** Cada punto (`LocationPoint`) recibido se:
        -   Almacena temporalmente en el estado de `TrackingController`.
        -   Persiste inmediatamente en la base de datos local (`ObjectBox`) para proteger contra cierres inesperados.
        -   Utiliza para recalcular: Distancia total (fórmula de Haversine), Velocidad actual, Ritmo Promedio (Pace).
    *   **Finalización:** Al detener, se guardan las métricas finales y se procesa el territorio.

### B. Territorio Conquistado (Dominio)

La característica distintiva de STAMIN es visualizar el área "conquistada" durante la carrera.

1.  **Cálculo:** Utilizamos el algoritmo **Convex Hull** (Cierre Convexo) implementado en `TerritoryHelper`.
    *   *Input:* Lista de todos los puntos GPS (`List<LocationPoint>`).
    *   *Output:* Lista ordenada de puntos que forman el polígono exterior envolvente mínimo (`List<LocationPoint>`).
2.  **Visualización:**
    *   Se dibuja en `RunSummaryScreen` usando `flutter_map`.
    *   **Estilo:** Polígono naranja semitransparente con borde grueso punteado (estilo retro/pixel).
    *   **Área:** Calculamos el área en metros cuadrados (`m²`) del polígono resultante para mostrar al usuario su "Dominio".

## 2. Gamificación: XP y Progresión

El sistema motiva al usuario convirtiendo su esfuerzo físico en progreso dentro del juego.

### A. Experiencia (XP)

La experiencia se calcula mediante una fórmula personalizada en `XpCalculator`:

> **XP Base =** (Distancia en km * 100) + (Tiempo en min * 2)

*   **Distancia:** Factor principal. Cada kilómetro otorga 100 XP.
*   **Tiempo:** Factor secundario. Recompensa la constancia (2 XP por minuto).

### B. Sistema de Niveles

El usuario tiene un perfil persistente (`UserProfile`) con un `Level` actual.

1.  **Umbrales:** Cada nivel requiere una cantidad creciente de XP acumulada para alcanzar el siguiente.
    *   *Nivel 1 -> 2:* 1000 XP
    *   *Nivel 2 -> 3:* 2500 XP
    *   *Nivel 3 -> 4:* 5000 XP
    *   *...* (Definido en `LevelCalculator`).
2.  **Level Up:** Al finalizar una sesión, sumamos la XP ganada al total del usuario. Si supera el umbral del nivel actual, se dispara una notificación de "¡LEVEL UP!" y se actualiza el perfil en la base de datos.

### C. Persistencia

Todos los datos de progreso (Nivel, XP Total, Distancia Total Acumulada) se guardan localmente en `ObjectBox` y están disponibles offline.
