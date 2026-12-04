import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:serum_business/serum_business.dart';
import 'package:serum_mobile/src/modules/order/widgets/order_analytic_result_item.dart';

void main() {
  final nowMs = DateTime.now().millisecondsSinceEpoch;

  ReferenceValue reference({
    String gender = 'both',
    double minValue = 70,
    double maxValue = 100,
    bool useGender = false,
    bool useAge = false,
  }) {
    return ReferenceValue(
      patientType: 'general',
      gender: gender,
      minAgeDays: 0,
      maxAgeDays: 36500,
      minValue: minValue,
      maxValue: maxValue,
      useGender: useGender,
      useAge: useAge,
    );
  }

  PatientInfo patient({String gender = 'M'}) {
    return PatientInfo(
      name: 'Paciente de prueba',
      dateOfBirth: nowMs - (30 * 365 * 86400000),
      gender: gender,
    );
  }

  Future<void> pumpItem(
    WidgetTester tester, {
    required OrderTestResult result,
    required PatientInfo patientInfo,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: OrderAnalyticResultItem(
            result: result,
            patientInfo: patientInfo,
            orderCreatedAt: nowMs,
          ),
        ),
      ),
    );
  }

  testWidgets('Recalcula H ignorando un flag guardado NORMAL', (tester) async {
    final result = OrderTestResult(
      labTestId: 'lt-glucosa',
      parameterName: 'Glucosa',
      dataType: 'numeric',
      unitOfMeasure: 'mg/dL',
      referenceValues: [reference()],
      resultValue: '150',
      alertFlag: 'NORMAL',
    );

    await pumpItem(tester, result: result, patientInfo: patient());

    expect(find.text('Alto'), findsOneWidget);
    expect(find.text('Normal'), findsNothing);
  });

  testWidgets('Recalcula L ignorando un flag guardado HIGH', (tester) async {
    final result = OrderTestResult(
      labTestId: 'lt-glucosa',
      parameterName: 'Glucosa',
      dataType: 'numeric',
      unitOfMeasure: 'mg/dL',
      referenceValues: [reference()],
      resultValue: '60',
      alertFlag: 'HIGH',
    );

    await pumpItem(tester, result: result, patientInfo: patient());

    expect(find.text('Bajo'), findsOneWidget);
    expect(find.text('Alto'), findsNothing);
  });

  testWidgets('Muestra Sin evaluar en resultados de texto con valor', (tester) async {
    final result = OrderTestResult(
      labTestId: 'lt-macro',
      parameterName: 'Descripción macroscópica',
      dataType: 'text',
      resultValue: 'Lesión de 2 cm',
    );

    await pumpItem(tester, result: result, patientInfo: patient());

    expect(find.text('Sin evaluar'), findsOneWidget);
    expect(find.text('Normal'), findsNothing);
  });

  testWidgets('Muestra Sin evaluar en numéricos no parseables con rango resuelto', (tester) async {
    final result = OrderTestResult(
      labTestId: 'lt-glucosa',
      parameterName: 'Glucosa',
      dataType: 'numeric',
      unitOfMeasure: 'mg/dL',
      referenceValues: [reference()],
      resultValue: 'N/A',
      alertFlag: 'NORMAL',
    );

    await pumpItem(tester, result: result, patientInfo: patient());

    expect(find.text('Sin evaluar'), findsOneWidget);
    expect(find.text('Normal'), findsNothing);
    expect(find.text('Alto'), findsNothing);
    expect(find.text('Bajo'), findsNothing);
  });

  testWidgets('Muestra Sin evaluar si un cualitativo no tiene valor esperado', (tester) async {
    final result = OrderTestResult(
      labTestId: 'lt-vdrl',
      parameterName: 'VDRL',
      dataType: 'qualitative',
      resultValue: 'Reactivo',
    );

    await pumpItem(tester, result: result, patientInfo: patient());

    expect(find.text('Sin evaluar'), findsOneWidget);
    expect(find.text('Normal'), findsNothing);
    expect(find.text('Anormal'), findsNothing);
  });

  testWidgets('Muestra Sin rango y no H/L guardados cuando no hay rango aplicable', (tester) async {
    final result = OrderTestResult(
      labTestId: 'lt-glucosa',
      parameterName: 'Glucosa',
      dataType: 'numeric',
      unitOfMeasure: 'mg/dL',
      referenceValues: [
        reference(gender: 'female', useGender: true),
      ],
      resultValue: '150',
      alertFlag: 'HIGH',
    );

    await pumpItem(tester, result: result, patientInfo: patient());

    expect(find.text('Sin rango'), findsOneWidget);
    expect(find.text('Alto'), findsNothing);
    expect(find.text('Bajo'), findsNothing);
    expect(find.textContaining('Sin rango para esta edad/género'), findsOneWidget);
  });

  testWidgets('Muestra Sin datos cuando el paciente no tiene demografía', (tester) async {
    final result = OrderTestResult(
      labTestId: 'lt-glucosa',
      parameterName: 'Glucosa',
      dataType: 'numeric',
      unitOfMeasure: 'mg/dL',
      referenceValues: [reference(useAge: true)],
      resultValue: '150',
      alertFlag: 'HIGH',
    );

    await pumpItem(
      tester,
      result: result,
      patientInfo: PatientInfo(
        name: 'Paciente sin demografía',
        dateOfBirth: 0,
        gender: '',
      ),
    );

    expect(find.text('Sin datos'), findsOneWidget);
    expect(find.textContaining('Sin datos demográficos'), findsOneWidget);
    expect(find.text('Alto'), findsNothing);
    expect(find.text('Bajo'), findsNothing);
  });
}
