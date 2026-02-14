// Test principal de verificación de widgets para STAMIN.
//
// Este test verifica que la app se inicializa correctamente
// con el widget raíz StaminApp.

import 'package:flutter_test/flutter_test.dart';
import 'package:stamin/app.dart';

void main() {
  testWidgets(
    'StaminApp se renderiza correctamente',
    (WidgetTester tester) async {
      // Construir la app y disparar un frame.
      await tester.pumpWidget(const StaminApp());

      // Verificar que el título "STAMIN" aparece.
      expect(find.text('STAMIN'), findsOneWidget);

      // Verificar que el subtítulo "Fitness RPG" aparece.
      expect(find.text('Fitness RPG'), findsOneWidget);

      // Verificar que el botón START existe.
      expect(find.text('START'), findsOneWidget);
    },
  );
}
