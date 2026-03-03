# STAMIN - Indice de Documentacion Tecnica

Este documento es el punto de entrada a toda la documentacion tecnica del proyecto STAMIN. Cada seccion referencia el archivo correspondiente donde se amplia el tema.

---

## Documentos de Referencia

### ARCHITECTURE.md
Descripcion de la arquitectura de software del proyecto. Cubre los principios de Clean Architecture aplicados en Flutter, la estructura de directorios, las capas del sistema (Domain, Data, Presentation) y el flujo unidireccional de datos.

Referencia: `.docs/ARCHITECTURE.md`

### STACK.md
Inventario del stack tecnologico utilizado. Detalla cada libreria y herramienta del proyecto, su version aproximada, su rol dentro de la aplicacion y la justificacion de su inclusion.

Referencia: `.docs/STACK.md`

### SERVICES.md
Documentacion de todas las funciones publicas de los servicios y utilidades del nucleo del proyecto. Incluye `RetroSoundService`, `ObjectBoxService`, `TerritoryHelper` y `XpCalculator`.

Referencia: `.docs/SERVICES.md`

### DATA_PERSISTENCE_LOCAL.md
Documentacion del modelo de datos y la capa de persistencia local. Describe las entidades de ObjectBox (`RunSessionModel`, `LocationPointModel`, `UserProfileModel`), los repositorios de datos y el manejo de cambios de esquema.

Referencia: `.docs/DATA_PERSISTENCE_LOCAL.md`

### UI_UX.md
Guia de estilos y sistema de diseno visual. Documenta la paleta de colores, la tipografia, los componentes reutilizables del Design System (`PixelButton`, `PixelContainer`, `PixelIcon`) y las especificaciones visuales de cada pantalla.

Referencia: `.docs/UI_UX.md`

### CURRENT_STATE.md
Estado actual del proyecto al momento de la ultima actualizacion. Registra los hitos completados del MVP, el backlog tecnico pendiente y el contexto del entorno de desarrollo y compilacion.

Referencia: `.docs/CURRENT_STATE.md`

### TROUBLESHOOTING.md
Guia de solucion a errores conocidos de compilacion y configuracion del entorno Android (Gradle, NDK, Kotlin). Incluye causas, sintomas y soluciones verificadas.

Referencia: `.docs/TROUBLESHOOTING.md`

---

## Documentos de Diseno Funcional (Backlog)

Los siguientes documentos describen funcionalidades planificadas o en diseno que aun no han sido implementadas en el codigo fuente. Sirven como especificaciones para futuras iteraciones.

### functions/Avatar.md
Especificacion completa del sistema de avatar personalizable: motor de capas (Paper Doll), recoloreo dinamico mediante Grayscale Masks, estructura de assets y modelo de datos `AvatarConfig`.

### functions/Competition.md
Diseno de la mecanica de competencia territorial entre usuarios. Define la logica de superposicion de poligonos GPS, la base de datos de territorios globales y las reglas de conquista y perdida de zonas.

### functions/functions.md
Especificacion general de funcionalidades del producto: sistema de actividades multiples, integracion social, notificaciones de desafios y logros desbloqueables.

### functions/GPS_GAMIFICATION.md
Detalle de los algoritmos de gamificacion basados en GPS: calculo del Convex Hull, asignacion de XP por territorio conquistado y visualizacion del dominio en el mapa.

### functions/ACTIVITY_TRACKING.md
Especificaciones del sistema de seguimiento cinematico diario: integracion del podometro nativo, persistencia del historial de pasos y visualizacion en el historial de actividad.

---

## Estructura del Codigo Fuente

El codigo fuente reside en `lib/` y se organiza en dos ramas principales:

`lib/core/` contiene los modulos transversales utilizados por multiples features: configuracion del router, servicios del nucleo (ObjectBox, sonido retro), tema visual, utilidades matematicas y widgets genericos reutilizables.

`lib/features/` contiene cada funcionalidad de negocio en su propia carpeta aislada, subdividida internamente en las tres capas de Clean Architecture:
- `activity/` - Podometro, historial de pasos diarios.
- `gamification/` - Perfil de usuario, niveles y sistema XP.
- `home/` - Pantalla principal (mapa), historial de sesiones.
- `run_tracking/` - GPS, controlador de sesion, resumen post-carrera.
- `settings/` - Configuraciones de la aplicacion.
- `auth/` - Modulo de autenticacion (estructura base).
