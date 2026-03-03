# Stack Tecnologico de STAMIN

Este documento detalla las tecnologias y librerias utilizadas en el proyecto, con una descripcion de su rol y la justificacion de su inclusion.

---

## 1. Nucleo (Framework y Lenguaje)

Flutter SDK - Framework multiplataforma de Google para construir interfaces nativas de alta calidad en iOS y Android desde una unica base de codigo. El motor de renderizado Skia permite la estetica Pixel Art y las animaciones fluidas que requiere el proyecto.

Dart - Lenguaje de programacion fuertemente tipado, null-safe y compilado a codigo nativo (AOT). Su modelo de programacion asincrono (async/await, Streams) es fundamental para el manejo del GPS y los sensores del dispositivo.

## 2. Gestion de Estado e Inyeccion de Dependencias

Riverpod (`flutter_riverpod` + `riverpod_annotation`) - Solucion robusta para gestion de estado e inyeccion de dependencias. Permite manejar el estado global y local de la app, inyectar repositorios y servicios, y gestionar flujos asincronos de forma segura y testable. Ofrece seguridad de tipos en tiempo de compilacion y completa independencia del arbol de widgets.

## 3. Base de Datos Local (Persistencia Offline-First)

ObjectBox (`objectbox` + `objectbox_flutter_libs`) - Base de datos embebida NoSQL de alto rendimiento para objetos Dart. Esencial para una app de tracking GPS que debe funcionar sin conexion a internet. Ofrece velocidades de escritura muy superiores a SQLite para operaciones de alta frecuencia (un punto GPS por segundo). Los modelos persistidos son `RunSessionModel`, `LocationPointModel`, `UserProfileModel` y `DailyActivityModel`.

## 4. Geolocalizacion y Mapas

Geolocator (`geolocator`) - Acceso a la API de ubicacion nativa del dispositivo. Provee un stream de posicion GPS en tiempo real y utilidades para calcular distancias y velocidades entre coordenadas.

Flutter Map (`flutter_map`) - Libreria de renderizado de mapas basada en Leaflet, completamente configurada en Dart. Se eligio sobre Google Maps SDK por ser mas ligera, totalmente personalizable en codigo y compatible con multiples proveedores de tiles (CartoDB, OpenStreetMap).

LatLong2 (`latlong2`) - Utilidades matematicas para coordenadas geograficas, usadas por `flutter_map` y `geolocator`.

## 5. Sensores del Dispositivo

Pedometer (`pedometer`) - Acceso al sensor de conteo de pasos (Step Counter) nativo de Android e iOS. Provee un stream de eventos de pasos acumulados desde el ultimo reinicio del dispositivo. Consumo energetico minimo al operar sobre hardware dedicado.

## 6. Audio

Audioplayers (`audioplayers`) - Reproductor de audio multiplataforma que soporta reproduccion desde buffers en memoria (`BytesSource`). Usado por `RetroSoundService` para reproducir el audio PCM sintetizado al vuelo sin archivos en disco.

## 7. UI y Estilizado

Google Fonts (`google_fonts`) - Carga de tipografias desde la CDN de Google Fonts. Se usa para la fuente "Press Start 2P", que define la identidad retro del proyecto.

Flutter Launcher Icons (`flutter_launcher_icons`) - Herramienta de generacion de iconos de aplicacion para Android e iOS desde una imagen fuente unica.

## 8. Utilidades

Permission Handler (`permission_handler`) - Gestion unificada de permisos del sistema operativo (ubicacion, reconocimiento de actividad) con una API consistente entre Android e iOS.

Intl (`intl`) - Internacionalizacion y formato de fechas, numeros y unidades. Usado para formatear pasos, distancias y fechas en el historial.

Path Provider (`path_provider`) - Acceso a los directorios del sistema de archivos del dispositivo, necesario para que ObjectBox ubique su almacenamiento en una ruta valida y persistente.

Package Info Plus (`package_info_plus`) - Acceso a metadatos del paquete de la app (version, build number).

## 9. Herramientas de Desarrollo

Build Runner (`build_runner`) - Generador de codigo en tiempo de desarrollo. Produce `objectbox.g.dart` (esquema de ObjectBox) y los archivos `.g.dart` de Riverpod. Debe ejecutarse despues de modificar cualquier entidad anotada con `@Entity` o cualquier provider con `@riverpod`.

Flutter Lints (`flutter_lints`) - Reglas de analisis estatico para Dart que aseguran calidad y consistencia de codigo. Configuradas en `analysis_options.yaml`.
