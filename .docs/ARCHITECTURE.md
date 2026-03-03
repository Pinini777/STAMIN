# Arquitectura del Proyecto STAMIN

El proyecto STAMIN aplica los principios de Clean Architecture adaptados al ecosistema Flutter. La arquitectura prioriza la separacion de responsabilidades, la testabilidad y la mantenibilidad a largo plazo.

## Principios Fundamentales

Independencia de frameworks: la logica de negocio central no depende de la interfaz de usuario ni de frameworks externos. Flutter o Riverpod pueden reemplazarse sin modificar las entidades del dominio.

Testabilidad: la logica de negocio puede probarse de forma aislada, sin la UI, la base de datos ni dependencias externas.

Independencia de la base de datos: el dominio define contratos en forma de interfaces abstractas; la capa de datos los implementa. ObjectBox puede sustituirse sin tocar la logica de negocio.

## Estructura de Directorios

El codigo fuente reside en `lib/` y se organiza en dos ramas principales: `core/` para el nucleo compartido y `features/` para las funcionalidades de negocio.

### lib/core/

Contiene codigo reutilizable y transversal a multiples features.

`config/` - Configuracion del router de navegacion y constantes globales.

`errors/` - Clases base para el manejo de errores del dominio.

`services/` - Servicios de infraestructura agnosticos del dominio: `ObjectBoxService` para la base de datos y `RetroSoundService` para el audio sintetizado.

`theme/` - Definiciones de diseno: paleta de colores (`AppColors`), estilos de texto (`AppTextStyles`), tema de la app (`AppTheme`) y extensiones de tema.

`utils/` - Funciones auxiliares puras como `TerritoryHelper` para calculos geoespaciales.

`widgets/` - Componentes de UI genericos reutilizables: `PixelButton`, `PixelContainer`, `PixelIcon`, `PixelBorder`.

### lib/features/

Cada funcionalidad principal de negocio reside en su propia carpeta aislada, subdividida en tres capas:

#### A. Data (Capa de Datos)

Responsable de la recuperacion y persistencia de informacion.

`models/` - Representaciones de datos especificas de la infraestructura (modelos ObjectBox anotados con `@Entity`).

`repositories/` - Implementaciones concretas de los contratos del dominio. Aqui se decide como se persisten los datos.

#### B. Domain (Capa de Dominio)

El nucleo de la logica de negocio. No debe tener dependencias de Flutter (widgets) ni de librerias de terceros complejas.

`entities/` - Objetos de negocio puros e inmutables: `RunSession`, `LocationPoint`, `UserProfile`, `DailyStepRecord`.

`repositories/` - Interfaces abstractas que definen que operaciones existen, sin especificar como se realizan.

`services/` - Logica de negocio pura que no pertenece a ninguna entidad especifica, como `XpCalculator`.

#### C. Presentation (Capa de Presentacion)

Responsable de la UI y la gestion del estado visual.

`controllers/` o `notifiers/` - Gestionan el estado de la vista y la logica de interaccion. Se usan `Notifier` y `AsyncNotifier` de Riverpod.

`pages/` - Pantallas completas (Scaffolds) que consumen los Providers.

`providers/` - Definiciones de Riverpod para inyectar repositorios y controladores.

`widgets/` - Componentes de UI especificos de esta funcionalidad.

## Flujo de Datos

El flujo es unidireccional y sigue siempre la misma secuencia:

1. El usuario interactua con la UI (presiona un boton, navega a una pantalla).
2. El Controller recibe la accion y ejecuta la logica de negocio llamando al repositorio correspondiente.
3. El contrato del repositorio (dominio) define que operacion se realiza.
4. La implementacion del repositorio (datos) ejecuta la operacion real en ObjectBox o en el sensor del dispositivo.
5. El Controller actualiza su estado interno de forma inmutable.
6. La UI, que observa ese estado via `ref.watch()`, se redibuja automaticamente.

## Gestion de Estado

Se utiliza Riverpod (`flutter_riverpod` + `riverpod_annotation`) como solucion de gestion de estado e inyeccion de dependencias.

Las razones de esta eleccion son:

- Seguridad de tipos en tiempo de compilacion: los providers son verificados por el compilador de Dart, eliminando errores causados por keys o tipos incorrectos en tiempo de ejecucion.
- Independencia del arbol de widgets: la logica de negocio no necesita `BuildContext` para acceder a dependencias.
- Facilidad para testear: los providers se pueden sobreescribir en tests sin modificar el codigo de produccion.

Los controladores exponen un estado inmutable (por ejemplo, `TrackingState`) que la UI consume mediante `ref.watch()`. Las acciones se envian mediante `ref.read(provider.notifier).accion()`.
