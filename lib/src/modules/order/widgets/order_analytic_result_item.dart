import 'package:material_ui/material_ui.dart';
import 'package:serum_business/serum_business.dart';
import 'package:serum_mobile/config/app_theme.dart';
import 'package:serum_mobile/src/widgets/common/medical_flag_badge.dart';

/// Elemento de fila para desplegar un resultado analítico con rango de referencia y alerta médica.
class OrderAnalyticResultItem extends StatelessWidget {
  final OrderTestResult result;
  final PatientInfo? patientInfo;
  final int? orderCreatedAt;

  const OrderAnalyticResultItem({
    super.key,
    required this.result,
    this.patientInfo,
    this.orderCreatedAt,
  });

  @override
  Widget build(BuildContext context) {
    final hasValue = result.resultValue?.trim().isNotEmpty == true;
    final evaluation = const ClinicalEvaluationService().evaluate(
      ClinicalEvaluationInput(
        dateOfBirthMs: patientInfo?.dateOfBirth ?? 0,
        explicitAgeYears: patientInfo?.explicitAge,
        referenceDateMs: orderCreatedAt ?? 0,
        gender: patientInfo?.gender ?? '',
        dataType: result.dataType,
        resultValue: result.resultValue,
        expectedQualitativeValue: result.expectedQualitativeValue,
        referenceValues: result.referenceValues,
      ),
    );

    final reference = evaluation.reference;

    String rangeText = '';
    if (reference != null) {
      final unit = result.unitOfMeasure.trim();
      rangeText =
          '${reference.minValue} - ${reference.maxValue}'
          '${unit.isNotEmpty ? ' $unit' : ''}';
    } else if (result.dataType == 'numeric') {
      rangeText = evaluation.hasDemographics
          ? 'Sin rango para esta edad/género'
          : 'Sin datos demográficos';
    }

    final flag = switch (evaluation.status) {
      ClinicalEvaluationStatus.pending => 'PENDIENTE',
      ClinicalEvaluationStatus.normal => 'NORMAL',
      ClinicalEvaluationStatus.high => 'H',
      ClinicalEvaluationStatus.low => 'L',
      ClinicalEvaluationStatus.abnormal => 'ABNORMAL',
      ClinicalEvaluationStatus.noReference => 'SIN RANGO',
      ClinicalEvaluationStatus.noDemographics => 'SIN DATOS',
      ClinicalEvaluationStatus.notEvaluable => 'SIN EVALUAR',
    };

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Row(
        children: [
          Expanded(
            flex: 6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  result.parameterName,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (rangeText.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    'Ref: $rangeText',
                    style: const TextStyle(
                      fontSize: 11,
                      color: ColorPalette.outline,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                hasValue ? '${result.resultValue} ${result.unitOfMeasure}' : 'Pendiente',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: hasValue ? ColorPalette.onSurface : ColorPalette.outline,
                ),
              ),
              if (hasValue) ...[
                const SizedBox(height: 4),
                MedicalFlagBadge(
                  flag: flag,
                  compact: true,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
