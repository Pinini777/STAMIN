# Persistencia y Modelo de Datos Local

STAMIN utiliza una arquitectura Offline-First basada en ObjectBox. Todos los datos se persisten localmente en el dispositivo, garantizando disponibilidad sin conexion a internet y rendimiento optimo para escrituras de alta frecuencia (puntos GPS cada segundo).

---

## 1. ObjectBox: Motor de Base de Datos

ObjectBox es una base de datos embebida NoSQL orientada a objetos Dart. Su integracion elimina la necesidad de SQL y mapeos manuales. Sus principales ventajas para este proyecto son:

- Velocidad de escritura significativamente superior a SQLite, fundamental para persistir puntos GPS continuos sin afectar la fluidez de la UI.
- API de streams nativos que permite a Riverpod observar cambios en los datos de forma reactiva.
- Generacion automatica de codigo de acceso a datos mediante `build_runner`.

---

## 2. Modelos de Datos

Los modelos se definen en `lib/features/*/data/models/` y se anotan con `@Entity` para que ObjectBox genere el esquema de acceso. El archivo `objectbox-model.json` en `lib/` define el esquema versionado.

### RunSessionModel

Almacena los metadatos de una sesion de entrenamiento completa.

- `id` (Int64) - Identificador unico autogenerado por ObjectBox.
- `startTime` (DateTime) - Fecha y hora de inicio de la sesion.
- `endTime` (DateTime, nullable) - Fecha y hora de finalizacion. Es null mientras la sesion esta activa.
- `totalDistanceMeters` (Double) - Distancia total recorrida en metros.
- `elapsedSeconds` (Int) - Duracion total de la sesion en segundos.
- `xpEarned` (Int) - Puntos de experiencia ganados al completar la sesion.
- `areaSqM` (Double) - Area del territorio conquistado en metros cuadrados.
- `isCompleted` (Bool) - Indica si la sesion fue finalizada correctamente.
- `activityType` (String) - Tipo de actividad: "RUN", "WALK" o "CYCLING".

### LocationPointModel

Representa un unico punto geografico capturado durante una sesion activa.

- `id` - Identificador unico autogenerado.
- `sessionId` - Clave foranea logica que referencia al `id` de `RunSessionModel`. La relacion 1:N se implementa mediante este campo (ObjectBox no utiliza joins relacionales).
- `latitude` (Double) - Coordenada de latitud.
- `longitude` (Double) - Coordenada de longitud.
- `altitude` (Double) - Altura sobre el nivel del mar en metros.
- `speed` (Double) - Velocidad instantanea en metros por segundo.
- `timestamp` (DateTime) - Momento exacto de captura del punto.

### UserProfileModel

Almacena el progreso acumulado del usuario. Siempre existe un unico registro con `id = 1`.

- `id` - Siempre 1 para usuario local unico.
- `username` - Nombre visible en la interfaz.
- `level` - Nivel actual alcanzado por el usuario.
- `currentXp` - XP acumulada dentro del nivel actual.
- `totalDistance` - Distancia historica total en metros.
- `totalRuns` - Cantidad de sesiones completadas.

### DailyActivityModel

Almacena el registro de pasos de un dia especifico, gestionado por `ActivityRepositoryImpl`.

- `id` - Identificador unico.
- `date` (String) - Fecha en formato ISO 8601 (yyyy-MM-dd).
- `steps` (Int) - Total de pasos contabilizados ese dia.

---

## 3. Repositorios de Datos

La interaccion con ObjectBox esta encapsulada en implementaciones concretas ubicadas en `lib/features/*/data/repositories/`. El dominio solo conoce las interfaces abstractas definidas en `lib/features/*/domain/repositories/`.

Para el detalle de cada metodo de repositorio, consultar `.docs/SERVICES.md`.

---

## 4. Migraciones y Cambios de Esquema

ObjectBox maneja automaticamente los cambios de esquema no destructivos (agregar campos con valores por defecto). Para cambios destructivos (renombrar propiedades, cambiar tipos) se requiere incrementar la version del esquema en `objectbox-model.json` y gestionar la migracion manualmente.

Hasta la fecha, no ha sido necesaria ninguna migracion destructiva.
