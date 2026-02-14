import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stamin/core/services/objectbox_service.dart';
import 'package:stamin/features/gamification/data/repositories/user_profile_repository_impl.dart';
import 'package:stamin/features/gamification/domain/entities/user_profile.dart';
import 'package:stamin/features/gamification/domain/repositories/user_profile_repository.dart';
import 'package:stamin/features/run_tracking/presentation/providers/tracking_providers.dart';

/// Provider del repositorio de perfil de usuario.
final userProfileRepositoryProvider = Provider<UserProfileRepository>((Ref ref) {
  final ObjectBoxService objectBox = ref.watch(objectBoxServiceProvider);
  return UserProfileRepositoryImpl(objectBox.store);
});

/// StreamProvider que emite el perfil del usuario actualizado.
/// Se usa un StreamController manual o simplemente refrescamos "on demand".
/// Para simplificar MVP: FutureProvider que se puede invalidar.
final userProfileProvider = FutureProvider<UserProfile>((Ref ref) async {
  final repository = ref.watch(userProfileRepositoryProvider);
  return repository.getProfile();
});
