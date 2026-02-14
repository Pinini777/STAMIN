// Feature: Auth (Autenticación)
//
// Para el MVP, la autenticación es SIMULADA:
// se crea un usuario local con un nombre elegido por el jugador.
//
// Estructura Clean Architecture:
//   data/       → Datasources locales (ObjectBox), Modelos DTO.
//   domain/     → Entidad User, interfaz AuthRepository, UseCases.
//   presentation/ → Pantalla de login/onboarding, providers Riverpod.
//
// TODO: Implementar en Fase 5 del Roadmap.
