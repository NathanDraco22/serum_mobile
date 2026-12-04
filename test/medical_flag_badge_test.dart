import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:serum_mobile/src/widgets/common/medical_flag_badge.dart';

void main() {
  Future<void> pumpBadge(WidgetTester tester, String? flag) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MedicalFlagBadge(flag: flag),
        ),
      ),
    );
  }

  group('MedicalFlagBadge', () {
    testWidgets("mapea 'H' a Alto", (tester) async {
      await pumpBadge(tester, 'H');

      expect(find.text('Alto'), findsOneWidget);
      expect(find.text('Normal'), findsNothing);
    });

    testWidgets("mapea 'L' a Bajo", (tester) async {
      await pumpBadge(tester, 'L');

      expect(find.text('Bajo'), findsOneWidget);
      expect(find.text('Normal'), findsNothing);
    });

    testWidgets("mapea 'ABNORMAL' a Anormal", (tester) async {
      await pumpBadge(tester, 'ABNORMAL');

      expect(find.text('Anormal'), findsOneWidget);
      expect(find.text('Normal'), findsNothing);
    });

    testWidgets("mapea 'SIN EVALUAR' a Sin evaluar", (tester) async {
      await pumpBadge(tester, 'SIN EVALUAR');

      expect(find.text('Sin evaluar'), findsOneWidget);
      expect(find.text('Normal'), findsNothing);
    });

    testWidgets('muestra Pendiente cuando el flag es null', (tester) async {
      await pumpBadge(tester, null);

      expect(find.text('Pendiente'), findsOneWidget);
      expect(find.text('Normal'), findsNothing);
    });

    testWidgets('muestra Pendiente cuando el flag está vacío', (tester) async {
      await pumpBadge(tester, '');

      expect(find.text('Pendiente'), findsOneWidget);
      expect(find.text('Normal'), findsNothing);
    });
  });
}
