import 'package:stamin/objectbox.g.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Servicio singleton para gestionar la instancia del Store de ObjectBox.
///
/// Se inicializa UNA VEZ al arrancar la app (desde main.dart).
/// Provee acceso al [Store] para que los repositorios
/// puedan abrir Boxes y ejecutar queries.
class ObjectBoxService {
  /// Instancia interna del store.
  late final Store store;

  /// Constructor privado — usar [create] para instanciar.
  ObjectBoxService._internal();

  /// Crea e inicializa el store de ObjectBox.
  ///
  /// Debe llamarse una sola vez, antes de cualquier operación de DB.
  /// Usa la función [openStore] generada por ObjectBox que maneja
  /// automáticamente el directorio y la carga de librerías nativas.
  static Future<ObjectBoxService> create() async {
    final service = ObjectBoxService._internal();
    service.store = await openStore();
    return service;
  }
}

/// Provider global para la instancia de ObjectBoxService.
/// Se sobreescribe en main.dart con el valor real.
final objectBoxServiceProvider = Provider<ObjectBoxService>((Ref ref) {
  throw UnimplementedError(
    'objectBoxServiceProvider debe ser sobreescrito con ProviderScope.overrides',
  );
});
