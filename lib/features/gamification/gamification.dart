// Feature: Gamification (Sistema RPG)
//
// Responsable de la lógica de "recompensa":
// - Cálculo de XP ganada por distancia/tiempo.
// - Niveles y progresión del avatar.
// - (Futuro) Ligas, temporadas, supply drops.
//
// Estructura Clean Architecture:
//   data/       → XpModel, StatsModel.
//   domain/     → XpCalculator, UserStats entity, UseCases.
//   presentation/ → SummaryScreen, XpBar widget, providers.
//
// TODO: Implementar en Fase 4 del Roadmap.
