# STAMIN - Documentacion de Servicios y Utilidades

Este documento cataloga todas las funciones publicas de los modulos del nucleo (`lib/core/`) y los servicios de dominio de cada feature. El objetivo es ofrecer una referencia rapida del contrato publico de cada componente sin necesidad de leer el codigo fuente.

---

## RetroSoundService

Archivo: `lib/core/services/retro_sound_service.dart`

Singletonque implementa un sintetizador de audio PCM de 8 bits. Genera formas de onda al vuelo utilizando `dart:math`, simulando el chip de sonido de una consola tipo NES/GameBoy. No requiere archivos de audio en disco; todos los sonidos se construyen matematicamente en tiempo de ejecucion y se reproducen a traves de `audioplayers`.

Para obtener la instancia unica: `RetroSoundService()`.

### playMenuSelect()
Signature: `Future<void> playMenuSelect()`

Reproduce un sonido de seleccion en menu o cambio de tab. Genera dos tonos cortos ascendentes (B5 a E6) usando onda cuadrada (Pulse), con una duracion de 120 ms. Estilo sonoro: coin de arcade.

### playButtonPress()
Signature: `Future<void> playButtonPress()`

Reproduce un sonido seco para pulsaciones de botones genericos. Genera una onda cuadrada muy breve (60 ms) con un leve descenso de pitch (de 600 Hz a 400 Hz). El decay de volumen es rapido para dar sensacion de impacto instantaneo.

### playActionStart()
Signature: `Future<void> playActionStart()`

Reproduce un sonido de accion positiva: iniciar o reanudar una actividad. Genera una onda cuadrada de 280 ms cuya frecuencia sube en curva exponencial (de 400 Hz a 1000 Hz). La rampa ascendente evoca el concepto de "1-Up" o recarga de energia.

### playActionStop()
Signature: `Future<void> playActionStop()`

Reproduce un sonido de accion negativa: pausar o detener. Genera una onda diente de sierra (Sawtooth) de 250 ms con pitch descendente (de 800 Hz a 300 Hz). La onda Sawtooth produce un timbre mas rasposo que la onda cuadrada, reforzando la semantica de interrupcion.

### playSuccess()
Signature: `Future<void> playSuccess()`

Reproduce una pequeña fanfarria de finalizacion. Genera una onda cuadrada de 350 ms dividida en tres segmentos iguales de frecuencia fija: C5 (523 Hz), E5 (659 Hz) y G5 (784 Hz). El resultado es un arpegio mayor ascendente, estilo "Level Clear" de juego retro.

### _synthesizeRetro(...)
Signature: `Uint8List _synthesizeRetro({ durationSeconds, frequencyFunc, waveType, volDecay, volumeOpt })`

Metodo privado. Motor generador de ondas. Construye un archivo WAV valido (cabeceras RIFF/fmt/data) en memoria y llena el buffer de muestras segun los parametros:

- `durationSeconds` - duracion total del sonido en segundos.
- `frequencyFunc` - funcion que recibe el progreso normalizado [0.0, 1.0] y devuelve la frecuencia instantanea en Hz. Permite modulacion de pitch dinamica.
- `waveType` - tipo de onda: 0 (Square/Pulso), 1 (White Noise), 2 (Triangle), 3 (Sawtooth).
- `volDecay` - coeficiente de decaimiento del volumen a lo largo del tiempo. Un valor de 1.0 lleva el volumen a cero al final del clip. Valores mayores lo acortan.
- `volumeOpt` - volumen maestro del clip. Escala el rango de amplitud PCM de 8 bits (0-255 centrado en 128).

El sample rate es 22050 Hz intencional (calidad retro). La profundidad de bit es 8 bits, mono.

---

## ObjectBoxService

Archivo: `lib/core/services/objectbox_service.dart`

Servicio singleton que gestiona el ciclo de vida del `Store` de ObjectBox. Es responsable de la inicializacion de la base de datos local al arrancar la app. Los repositorios obtienen acceso al store a traves del provider Riverpod `objectBoxServiceProvider`.

### ObjectBoxService.create()
Signature: `static Future<ObjectBoxService> create()`

Constructor de fabrica asincrono. Inicializa el store de ObjectBox llamando a `openStore()` (funcion generada por el build_runner). Debe invocarse una sola vez desde `main.dart` antes de crear el `ProviderScope`. Devuelve la instancia configurada al completar.

### store
Tipo: `Store` (ObjectBox)

Propiedad de instancia que expone el store activo. Los repositorios utilizan `store.box<T>()` para obtener acceso a las colecciones de datos tipadas.

---

## TerritoryHelper

Archivo: `lib/core/utils/territory_helper.dart`

Clase utilitaria estatica. Provee los calculos geometricos necesarios para la mecanica de conquista territorial: calculo del poligono convexo a partir de puntos GPS y calculo del area de dicho poligono en metros cuadrados.

### calculateConvexHull(points)
Signature: `static List<LocationPoint> calculateConvexHull(List<LocationPoint> points)`

Calcula el Convex Hull (envolvente convexa) de una lista de puntos geograficos usando el algoritmo Monotone Chain. Devuelve la lista de puntos que forman el poligono exterior minimo que contiene a todos los puntos de entrada. Si la lista tiene menos de 3 puntos, la devuelve sin modificar (no es posible formar un poligono).

Complejidad: O(n log n) por la ordenacion inicial.

Parametros:
- `points` - lista de `LocationPoint` con latitud y longitud.

Retorno: lista de `LocationPoint` que define los vertices del Convex Hull en orden.

### calculateArea(polygon)
Signature: `static double calculateArea(List<LocationPoint> polygon)`

Calcula el area en metros cuadrados de un poligono cerrado usando la Formula de Shoelace (Gauss). Proyecta las coordenadas geograficas a un sistema local cartesiano (metros) relativo al primer punto del poligono, lo que ofrece precision adecuada para distancias urbanas tipicas de una sesion de carrera.

Si el area calculada es menor a 100 m2, devuelve 0.0 para filtrar el ruido geospacial de rutas demasiado pequeñas o degeneradas.

Parametros:
- `polygon` - lista de `LocationPoint` que forman el poligono (debe tener al menos 3 puntos).

Retorno: area en metros cuadrados como `double`. Devuelve 0.0 si el poligono tiene menos de 3 puntos o si el area es menor al umbral de ruido.

### _crossProduct(o, a, b)
Signature: `static double _crossProduct(LocationPoint o, LocationPoint a, LocationPoint b)`

Metodo privado. Calcula el producto vectorial cruzado 2D de tres puntos para determinar su orientacion (horario, antihorario o colineal). Usado internamente por `calculateConvexHull` para decidir si un punto debe incluirse en el hull.

---

## XpCalculator

Archivo: `lib/features/gamification/domain/services/xp_calculator.dart`

Clase abstracta final con metodos estaticos. Contiene la logica de calculo de puntos de experiencia (XP) ganados en una sesion de entrenamiento. Al ser una clase abstracta final, no puede ser instanciada ni extendida; todos sus metodos son de acceso directo por clase.

### calculate(distanceMeters, elapsedSeconds)
Signature: `static int calculate({ required double distanceMeters, required int elapsedSeconds })`

Calcula el total de XP ganado en una sesion de carrera o caminata.

La formula utilizada es:

- XP por distancia: 100 XP por cada kilometro recorrido. (`distanceMeters / 1000 * 100`)
- XP por tiempo: 5 XP por cada minuto de actividad. (`elapsedSeconds / 60 * 5`)
- XP total = XP por distancia + XP por tiempo, redondeado hacia abajo.

Parametros:
- `distanceMeters` - distancia total recorrida en metros.
- `elapsedSeconds` - duracion total de la sesion en segundos.

Retorno: entero con el total de XP calculado.

---

## ActivityRepositoryImpl

Archivo: `lib/features/activity/data/repositories/activity_repository_impl.dart`

Implementacion concreta de `ActivityRepository`. Gestiona el pedometro nativo del dispositivo a traves del paquete `pedometer`, persiste el conteo diario de pasos en ObjectBox y expone un `Stream<int>` reactivo para que la UI se actualice en tiempo real.

### initialize()
Signature: `Future<void> initialize()`

Solicita el permiso `ACTIVITY_RECOGNITION` al sistema operativo (requerido en Android 10+). Carga el estado de calibracion del pedometro guardado desde la ultima sesion y suscribe el stream del sensor al metodo `_onStepCount`. Si el permiso es denegado, registra el evento en consola pero no lanza excepcion.

### startListening()
Signature: `Future<void> startListening()`

Suscribe la aplicacion al stream nativo de conteo de pasos (`Pedometer.stepCountStream`). Cada evento nuevo del sensor se procesa en `_onStepCount`.

### stopListening()
Signature: `void stopListening()`

Cancela la suscripcion activa al stream del sensor. Se llama tipicamente al pausar la app o al finalizar el ciclo de vida del widget.

### getDailyHistory(days)
Signature: `Future<List<DailyStepRecord>> getDailyHistory(int days)`

Consulta la base de datos local y devuelve el historial de registros diarios de pasos de los ultimos `days` dias, en orden cronologico descendente. Cada entrada es un `DailyStepRecord` con la fecha y el total de pasos de ese dia.

---

## TrackingRepositoryImpl

Archivo: `lib/features/run_tracking/data/repositories/tracking_repository_impl.dart`

Implementacion concreta de `TrackingRepository`. Gestiona todas las operaciones de lectura y escritura de sesiones de carrera y puntos GPS en ObjectBox.

### createSession(activityType)
Signature: `Future<RunSession> createSession(ActivityType activityType)`

Crea una nueva sesion de carrera en la base de datos marcandola como activa (`isCompleted = false`), registrando el tipo de actividad y la hora de inicio. Devuelve la entidad `RunSession` con el ID asignado por ObjectBox.

### saveLocationPoint(sessionId, point)
Signature: `Future<void> saveLocationPoint(int sessionId, LocationPoint point)`

Persiste un punto GPS individual asociado a una sesion activa. Se llama en cada tick del stream de geolocalizacion, por lo que esta optimizado para escrituras de alta frecuencia.

### finishSession(sessionId, metrics)
Signature: `Future<RunSession> finishSession(int sessionId, SessionMetrics metrics)`

Actualiza la sesion indicada con las metricas finales: distancia total, duracion, XP ganado, area conquistada y marca `isCompleted = true`. Devuelve la sesion actualizada.

### getAllSessions()
Signature: `Future<List<RunSession>> getAllSessions()`

Recupera todas las sesiones completadas ordenadas por fecha de inicio descendente. Usado por el historial de sesiones (Quest Log).

### getSession(id)
Signature: `Future<RunSession?> getSession(int id)`

Recupera una sesion especifica por su ID. Devuelve `null` si no existe.

---

## UserProfileRepositoryImpl

Archivo: `lib/features/gamification/data/repositories/user_profile_repository_impl.dart`

Implementacion concreta de `UserProfileRepository`. Gestiona el perfil unico del usuario (siempre con ID = 1) en ObjectBox, incluyendo nivel, XP acumulada y estadisticas de historial.

### getProfile()
Signature: `Future<UserProfile> getProfile()`

Carga el perfil del usuario desde ObjectBox. Si no existe (primera ejecucion), crea y persiste un perfil inicial con valores por defecto (nivel 1, XP = 0).

### addSessionData(distanceMeters, xpEarned)
Signature: `Future<UserProfile> addSessionData({ required double distanceMeters, required int xpEarned })`

Suma la distancia y el XP de una sesion completada al perfil del usuario. Recalcula si el XP acumulado supera el umbral del nivel actual, incrementando el nivel segun la curva de progresion definida. Persiste el perfil actualizado y lo devuelve.
