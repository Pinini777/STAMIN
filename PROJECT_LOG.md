# Project Log

## [2026-02-13 22:38] PERSISTENCIA FIX FINAL & TERRITORIO
- **DATA LAYER:** Actualizado Schema (`RunSession` + `RunSessionModel`) con `areaSqM` y `activityType`.
- **TRACKING CONTROLLER:** `stopTracking` ahora es robusto: `try/catch`, `await finishSession`, calcula `ConvexHull` y `Area` antes de guardar.
- **MAIN SCREEN UI:**
    - Header Reactivo: Muestra "RUNNER", "CYCLIST", "WALKER" según selección.
    - Stop Button: `showDialog` (Loading) -> `await` -> Navegación Segura con ID.
    - Manejo de errores con `SnackBar`.
- **MATH:** Implementado `TerritoryHelper` (Monotone Chain + Shoelace).

## [2026-02-13 21:50] Convex Hull & Visual Territory
- **Lógica de Territorio Real:** Implementado algoritmo **Convex Hull (Monotone Chain)** y **Shoelace Formula** en `TerritoryHelper`.
- **RunSummaryScreen Épico:**
    - Mapa de fondo estático con el Polígono del Territorio pintado.
    - Cálculo de área preciso en m².
    - Texto "TERRITORIO CONQUISTADO".
- **Persistencia A prueba de balas:** Confirmado el patrón `Stop -> Await Save -> Return ID -> Navigate`.

## [2026-02-13 19:01] MVP FINAL: Persistencia Robusta, Pixel Art & Territorio
- **FIX PERSISTENCIA (Save-First):**
    - `TrackingController.stopTracking` retorna `Future<int?> sessionId`.
    - `RunSummaryScreen` carga datos frescos por ID (`runSessionProvider`).
    - Eliminado riesgo de pérdida de datos por paso de argumentos en memoria.
- **CÁLCULO DE TERRITORIO (Dominio):**
    - Implementado `RunSession.approximateAreaSqM` (Bounding Box Area).
    - Muestra "DOMINIO" en m² en la pantalla de resumen.
- **UI RETRO GAMING (Overhaul):**
    - Nuevo widget `PixelButton`: Bordes duros, sombra sólida, fuente `Press Start 2P`.
    - Reemplazados botones redondeados en `MainScreen`, `RunControls` y `RunSummaryScreen`.
    - Estética consistente 8-bit en toda la app.
- **DOCUMENTACIÓN:**
    - Creado `README.md` oficial con arquitectura, features y setup.

## [2026-02-13 17:57] Fix de Flujo de Finalización: Botón FINALIZAR y Resumen "Misión Cumplida"
- **RunControls Rediseñado:**
    - Botón **PAUSA/REANUDAR** grande y claro.
    - Botón **FINALIZAR** (Rojo, Pixel Art) visible **SOLO** en estado de Pausa para evitar cierres accidentales.
- **RunSummaryScreen Actualizado:**
    - Mensaje **"MISIÓN CUMPLIDA"** en español y estilo Pixel Art.
    - Muestra stats completos: Distancia, Tiempo, Ritmo, Velocidad.
    - Animación de XP y Level Up.
- **Lógica de Navegación (MainScreen):**
    - `_onStopPressed` ahora limpia el mapa (`resetTracking`) antes de navegar al resumen, asegurando que al volver al Home esté listo para una nueva carrera.

## [2026-02-13 17:16] FIX CRÍTICO: Reactivación GPS Stream, Inmutabilidad Riverpod, Debug Overlay
- **TrackingController Rewrite:**
    - Exhaustive `debugPrint` at every lifecycle event: `startTracking`, `_onLocationReceived`, `stopTracking`, `pauseTracking`, `resumeTracking`, `dispose`.
    - **Immutability fix:** `List<LocationPoint>.unmodifiable([...old, new])` — guarantees new list reference that Riverpod detects.
    - **Save-before-reset:** `stopTracking()` captures `sessionId`, `distance`, `elapsedSeconds` BEFORE canceling streams and resetting state. Prevents "distance 0" saves.
    - Clear state transition logging with emoji markers for easy log filtering.
- **Repository Fix:**
    - `handleError` was silently swallowing ALL GPS errors → now logs both error and stackTrace.
    - Added `forceLocationManager: true` for better GPS reliability on some Android devices.
    - Added `debugPrint` for every raw Position received from Geolocator.
- **Debug Overlay (MainScreen):**
    - Live black terminal-style overlay showing `PTS: N | LAT: X | DIST: Y km` during tracking.
    - Allows real-time diagnosis: if PTS stays at 0, problem is GPS. If PTS grows but no polyline, problem is render.
- **_onStopPressed (MainScreen):**
    - Added logging to confirm session data before navigation. Handles `session == null` gracefully with state reset.
- **Android Permissions:**
    - Added `ACCESS_BACKGROUND_LOCATION` for Android 10+ (tracking with screen off).
    - Added `WAKE_LOCK` to prevent CPU sleep during active tracking.

## [2026-02-13 15:57] Fix Crítico: Polyline, Pace y Player Marker
- **Polyline (State Immutability):** Cambiado `[...list, item]` por `List<LocationPoint>.of(list)..add(item)` en `TrackingController._onLocationReceived`. Esto garantiza que Riverpod detecte la nueva referencia de lista y redibuje el `PolylineLayer`.
- **Debug GPS Pipeline:** Agregado `debugPrint` en cada punto GPS recibido: `DEBUG GPS: Lat X, Lng Y | Points: N | Dist: Z km`. Permite verificar si el problema es GPS o render.
- **Pace (Ritmo) Fix:**
    - Threshold subido de 10m a 100m para evitar valores absurdos al inicio.
    - Cap de 30 min/km para mostrar `--:--` en vez de números sin sentido.
    - Formato mejorado: `MM:SS` con padding (ej: `05:30` en vez de `5:30`).
- **Player Marker Rediseñado:** Reemplazado el `Image.asset(app_icon)` por un diseño de "Token" limpio:
    - 3 capas: Glow animado → Anillo blanco sólido → Círculo naranja con ícono `navigation_rounded`.
    - Usa `withValues()` en vez de `withOpacity()` (deprecado en Flutter 3.29).

## [2026-02-13 15:30] Fix de UI Overlay, Marcador de Usuario y Selector de Actividad
- **Fix White Block:** El panel inferior ahora es un `Card` flotante con `Positioned(bottom/left/right)` dentro del Stack, eliminando el bloque blanco que tapaba el mapa.
- **Selector de Actividad:** Agregado selector visual con iconos: 🚶 Walk, 🏃 Run, 🚴 Bike. Estado local con `ActivityType` enum.
- **Marcador de Usuario en Mapa:** El `MarkerLayer` ahora es SIEMPRE visible (no solo durante tracking). Incluye:
    - Animación de pulso (neon glow) usando `AnimatedBuilder` + `AnimationController`.
    - `CircleAvatar` con fallback a `Icons.navigation_rounded` si la imagen falla.
- **Auto-Follow durante Tracking:** La cámara sigue al usuario en tiempo real durante tracking activo.
- **GPS Independiente:** `_locateUser()` usa `Geolocator.getCurrentPosition()` directamente, independiente del `TrackingController`. El FAB de "Mi Ubicación" llama a esta misma función.
- **Tipo Fix:** Corregido `AsyncValue<dynamic>` → `AsyncValue<UserProfile>` para evitar errores de tipo en `_buildHeader`.

## [2026-02-13 01:20] Major UI Refactor: Clean/Map-First (Adidas/Strava Style)
- **Goal:** Move away from Dark/Pixel aesthetic to a clean, white, map-centric interface.
- **Changes:**
    - **Theme:** Switched to White/Light theme. Using `Inter` font for readability, keeping `Press Start 2P` for gamer identity elements.
    - **Map:**
        - Changed Tiles to CartoDB Positron (Light).
        - Disabled rotation.
        - Added dedicated "Center Location" FAB.
    - **Navigation:**
        - Created `MainScreen` as the new entry point.
        - Map is now the background of the Home screen.
    - **UI Components:**
        - Added Header Overlay for User Level/Avatar.
        - Added Bottom Action Card with "INICIAR" Gradient Button.
    - **Refactor:** Updated `RunControls` and `RunMetricsBar` to match the clean theme.
    - **Assets:** Renamed `app_icon.png.png` to `app_icon.png` and enabled in `pubspec.yaml`.
