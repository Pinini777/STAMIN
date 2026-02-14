import 'package:stamin/features/gamification/domain/entities/user_profile.dart';

/// Interfaz para gestionar el perfil del usuario.
abstract interface class UserProfileRepository {
  /// Obtiene el perfil actual. Si no existe, crea uno nuevo.
  Future<UserProfile> getProfile();

  /// Actualiza la XP y la distancia del usuario.
  ///
  /// [xpGained]: XP ganada en la última sesión.
  /// [distanceMeters]: Distancia recorrida en metros.
  ///
  /// Retorna el nuevo perfil actualizado.
  Future<UserProfile> addSessionData({
    required int xpGained,
    required double distanceMeters,
  });

  /// Permite cambiar el nombre del usuario.
  Future<UserProfile> updateName(String newName);
}
