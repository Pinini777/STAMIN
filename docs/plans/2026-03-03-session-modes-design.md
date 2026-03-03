# Design: Session Modes — Recorrido vs Dominio

Fecha: 2026-03-03
Estado: Aprobado

---

## Resumen

STAMIN soportara dos modos de sesion: **Recorrido** (sesion clasica) y **Dominio** (conquista de territorio). Cada modo tiene un flujo distinto, validaciones diferentes al finalizar, y una pantalla de resumen con diseño propio.

---

## 1. Modelo de Datos

### RunSession — Nuevo campo `sessionMode`

Agregar `String sessionMode` a:
- `RunSession` (entidad de dominio) — valores: `'RECORRIDO'` o `'DOMINIO'`
- `RunSessionModel` (modelo ObjectBox) — mismo campo persistido
- `TrackingState` (controlador) — para que la UI sepa en que modo esta en tiempo real

Valor por defecto: `'RECORRIDO'` (retrocompatible con sesiones existentes).

### TrackingRepository

- `createSession()` recibira `sessionMode` como parametro.
- `finishSession()` recibira `sessionMode` para persistirlo.

---

## 2. Flujo de Usuario

### 2.1 Seleccion de Modo (Modal al presionar PLAY)

Cuando el usuario presiona el boton START en `RunScreen`:

1. Se abre un Dialog pixelado con el titulo "ELIGE TU MISION".
2. Dos opciones:
   - **RECORRIDO** — Icono de camino. Subtitulo: "Registra tu ruta"
   - **DOMINIO** — Icono de bandera/escudo. Subtitulo: "Conquista territorio"
3. Si elige DOMINIO, se muestra un mensaje informativo:
   - "Tu dominio debe comenzar y terminar en el mismo punto. Cierra el area para conquistarla."
4. Al confirmar, inicia el tracking con el `sessionMode` correspondiente.

### 2.2 Durante la Sesion — Indicador de Modo

En la barra de metricas (`RunMetricsBar`), mostrar un badge/label con el modo actual:
- "RECORRIDO" o "DOMINIO"

### 2.3 Al Finalizar — Validacion Inteligente (Solo DOMINIO)

Cuando el usuario presiona FINALIZAR en modo DOMINIO:

1. Calcular distancia Haversine entre `routePoints.first` y `routePoints.last`.
2. Si distancia <= 10 metros → **Dominio Cerrado**. Proceder normalmente al resumen.
3. Si distancia > 10 metros → **Dominio Abierto**. Mostrar Warning Dialog:
   - Titulo: "DOMINIO NO CERRADO"
   - Mensaje: "Estas a X metros del punto de inicio. Si finalizas ahora, la sesion se guardara como Recorrido normal y no se calculara el dominio."
   - Boton 1: "SEGUIR CAMINANDO" (cierra dialog, vuelve al mapa)
   - Boton 2: "TERMINAR IGUAL" (guarda como RECORRIDO, sin area)

---

## 3. Calculo de Area — Convex Hull Mejorado

### Mejoras al `TerritoryHelper` actual:

1. **Filtrado de ruido GPS**: Antes de calcular el Convex Hull, eliminar puntos con accuracy > 20m o con velocidad anomala (saltos).
2. **Constante de conversion mejorada**: Usar la formula WGS84 real para `metersPerLat` en vez del valor hardcodeado.
3. **Validacion minima**: Requiere al menos 10 puntos para calcular area (antes eran 3).

### Area Proyeccion Geodesica

Reemplazar la constante `metersPerLat = 111132.954 - 559.822` por la formula real basada en latitud:

```
metersPerLat = 111132.92 - 559.82 * cos(2*lat) + 1.175 * cos(4*lat)
metersPerLon = 111412.84 * cos(lat) - 93.5 * cos(3*lat)
```

---

## 4. Pantallas de Resumen

### 4.1 Resumen RECORRIDO (Pantalla Clasica)

- Mapa (55% superior) mostrando solo la **Polyline** de la ruta en naranja.
- NO se dibuja el poligono Convex Hull.
- Panel inferior (45%) con stats: Distancia, Tiempo, Ritmo, XP.
- NO se muestra la card de "DOMINIO m2".

### 4.2 Resumen DOMINIO (Pantalla Immersiva)

- El mapa ocupa **100% de la pantalla** como fondo.
- Poligono Convex Hull dibujado sobre el mapa.
- Titulo "TERRITORIO CONQUISTADO" flotando arriba con gradiente fade.
- Stats flotando en la zona inferior sobre el mapa:
  - Contenedores con fondo semi-transparente oscuro (glassmorphism oscuro).
  - Tipografia Press Start 2P (pixel art).
  - Grid: DISTANCIA | TIEMPO | RITMO | DOMINIO (m2, destacado)
  - XP Bar encima de las stats.
- Boton "GUARDAR Y SALIR" flotante abajo.
- Todo sobre el mapa full-screen.

---

## 5. Archivos a Modificar/Crear

### Modificar:
- `domain/entities/run_session.dart` — campo sessionMode
- `data/models/run_session_model.dart` — campo sessionMode + mapping
- `domain/repositories/tracking_repository.dart` — sessionMode en createSession/finishSession
- `data/repositories/tracking_repository_impl.dart` — persistir sessionMode
- `presentation/controllers/tracking_controller.dart` — sessionMode en TrackingState
- `presentation/providers/tracking_providers.dart` — pasar sessionMode
- `presentation/pages/run_screen.dart` — modal de seleccion, validacion al finalizar
- `presentation/widgets/run_controls.dart` — logica de validacion DOMINIO
- `presentation/pages/run_summary_screen.dart` — bifurcar UI segun modo
- `core/utils/territory_helper.dart` — mejoras de calculo
- `presentation/widgets/run_metrics_bar.dart` — badge de modo

### Crear:
- `presentation/widgets/session_mode_dialog.dart` — modal de seleccion
- `presentation/widgets/domain_warning_dialog.dart` — warning de cierre
- `presentation/pages/domain_summary_screen.dart` — pantalla immersiva de dominio (o integrar en run_summary_screen)
