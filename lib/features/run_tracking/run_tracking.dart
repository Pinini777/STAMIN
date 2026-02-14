// Feature: Run Tracking (Tracking GPS en Tiempo Real)
//
// MÓDULO CORE del MVP. Responsable de:
// - Iniciar/Pausar/Detener una sesión de carrera.
// - Escuchar el stream de coordenadas GPS.
// - Dibujar la ruta en el mapa (Polyline sobre flutter_map).
// - Calcular distancia, tiempo y ritmo.
// - Persistir la sesión completa en ObjectBox.
//
// Estructura Clean Architecture:
//   data/       → GpsDataSource, RunSessionModel, LocationPointModel.
//   domain/     → RunSession entity, TrackingRepository interface, UseCases.
//   presentation/ → MapScreen, RunControlsWidget, providers Riverpod.
//
// TODO: Implementar en Fases 2-3 del Roadmap.
