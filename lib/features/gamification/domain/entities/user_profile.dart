import 'package:equatable/equatable.dart';

/// Entidad de dominio que representa el perfil del usuario.
///
/// Mantiene el estado de progresión (XP, Nivel, Distancia total).
class UserProfile extends Equatable {
  /// ID único del usuario (por ahora solo 1 usuario local).
  final int id;

  /// Nombre del usuario (por defecto "Runner").
  final String name;

  /// XP total acumulada.
  final int totalXp;

  /// Distancia total recorrida en metros.
  final double totalDistanceMeters;

  /// Crea un [UserProfile].
  const UserProfile({
    this.id = 0,
    required this.name,
    required this.totalXp,
    required this.totalDistanceMeters,
  });

  /// Nivel actual basado en XP.
  /// Fórmula: 1 nivel cada 1000 XP. Empieza en nivel 1.
  int get level => (totalXp / 1000).floor() + 1;

  /// XP necesaria para el siguiente nivel.
  int get xpForNextLevel => level * 1000;

  /// XP acumulada en el nivel actual.
  int get xpInCurrentLevel => totalXp % 1000;

  /// Progreso hacia el siguiente nivel (0.0 a 1.0).
  double get levelProgress => xpInCurrentLevel / 1000;

  /// Crea una copia con los campos modificados.
  UserProfile copyWith({
    int? id,
    String? name,
    int? totalXp,
    double? totalDistanceMeters,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      totalXp: totalXp ?? this.totalXp,
      totalDistanceMeters: totalDistanceMeters ?? this.totalDistanceMeters,
    );
  }

  /// Perfil inicial por defecto.
  factory UserProfile.initial() {
    return const UserProfile(
      id: 0,
      name: 'Runner',
      totalXp: 0,
      totalDistanceMeters: 0,
    );
  }

  @override
  List<Object?> get props => [id, name, totalXp, totalDistanceMeters];
}
