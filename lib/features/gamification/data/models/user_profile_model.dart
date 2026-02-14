import 'package:objectbox/objectbox.dart';
import 'package:stamin/features/gamification/domain/entities/user_profile.dart';

/// Modelo de ObjectBox para el perfil del usuario.
@Entity()
class UserProfileModel {
  /// ID único (siempre 1 para usuario local único).
  @Id()
  int id;

  /// Nombre del usuario.
  String name;

  /// XP total acumulada.
  int totalXp;

  /// Distancia total recorrida en metros.
  double totalDistanceMeters;

  UserProfileModel({
    this.id = 0,
    required this.name,
    required this.totalXp,
    required this.totalDistanceMeters,
  });

  /// Convierte el modelo a entidad de dominio.
  UserProfile toDomain() {
    return UserProfile(
      id: id,
      name: name,
      totalXp: totalXp,
      totalDistanceMeters: totalDistanceMeters,
    );
  }

  /// Crea el modelo desde la entidad de dominio.
  factory UserProfileModel.fromDomain(UserProfile profile) {
    return UserProfileModel(
      id: profile.id,
      name: profile.name,
      totalXp: profile.totalXp,
      totalDistanceMeters: profile.totalDistanceMeters,
    );
  }
}
