import 'package:stamin/features/gamification/data/models/user_profile_model.dart';
import 'package:stamin/features/gamification/domain/entities/user_profile.dart';
import 'package:stamin/features/gamification/domain/repositories/user_profile_repository.dart';
import 'package:stamin/objectbox.g.dart';

class UserProfileRepositoryImpl implements UserProfileRepository {
  final Box<UserProfileModel> _box;

  UserProfileRepositoryImpl(Store store)
      : _box = store.box<UserProfileModel>();

  @override
  Future<UserProfile> getProfile() async {
    // Intentar obtener el primer perfil (ID 1).
    // ObjectBox usa IDs > 0.
    final model = _box.get(1);

    if (model != null) {
      return model.toDomain();
    }

    // Si no existe, crear uno por defecto.
    final newModel = UserProfileModel(
      id: 0, // Auto-increment ID.
      name: 'Runner',
      totalXp: 0,
      totalDistanceMeters: 0.0,
    );
    _box.put(newModel); // Esto asignará ID 1 a newModel.id.

    return newModel.toDomain();
  }

  @override
  Future<UserProfile> addSessionData({
    required int xpGained,
    required double distanceMeters,
  }) async {
    var model = _box.get(1);
    
    // Safety check: si por alguna razón no existe, crearlo.
    model ??= UserProfileModel(
      id: 0,
      name: 'Runner',
      totalXp: 0,
      totalDistanceMeters: 0.0,
    );

    // Actualizar valores.
    model.totalXp += xpGained;
    model.totalDistanceMeters += distanceMeters;

    _box.put(model);
    return model.toDomain();
  }

  @override
  Future<UserProfile> updateName(String newName) async {
    var model = _box.get(1);
    if (model == null) {
      // Debería existir, pero por seguridad.
      final profile = await getProfile();
      model = UserProfileModel.fromDomain(profile);
    }
    
    model.name = newName;
    _box.put(model);
    return model.toDomain();
  }
}
