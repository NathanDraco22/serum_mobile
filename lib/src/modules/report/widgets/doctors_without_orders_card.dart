import 'package:material_ui/material_ui.dart';
import 'package:serum_business/serum_business.dart';
import 'package:serum_mobile/config/app_theme.dart';

class DoctorsWithoutOrdersCard extends StatelessWidget {
  final List<InactiveDoctorItem> doctors;

  const DoctorsWithoutOrdersCard({
    super.key,
    required this.doctors,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (doctors.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: ColorPalette.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: ColorPalette.outlineVariant,
            width: 0.8,
          ),
        ),
        alignment: Alignment.center,
        child: Column(
          children: [
            Icon(
              Icons.check_circle_outline_rounded,
              size: 40,
              color: ColorPalette.onSurfaceVariant.withAlpha(120),
            ),
            const SizedBox(height: 8),
            Text(
              'Todos los médicos registrados enviaron órdenes en este período',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: ColorPalette.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ColorPalette.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: ColorPalette.outlineVariant,
          width: 0.8,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: ColorPalette.primary.withAlpha(20),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person_off_outlined,
                  size: 16,
                  color: ColorPalette.primary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Médicos sin Órdenes',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                '${doctors.length} médicos',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: ColorPalette.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: doctors.length,
            separatorBuilder: (_, _) => Divider(
              height: 1,
              color: ColorPalette.outlineVariant.withAlpha(120),
            ),
            itemBuilder: (context, index) {
              final doctor = doctors[index];
              return ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 4,
                  vertical: 2,
                ),
                leading: CircleAvatar(
                  radius: 16,
                  backgroundColor: ColorPalette.surfaceContainerHigh,
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: ColorPalette.onSurfaceVariant,
                    ),
                  ),
                ),
                title: Text(
                  doctor.doctorName,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  doctor.specialty.isNotEmpty ? doctor.specialty : 'General',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: ColorPalette.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: const Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: ColorPalette.onSurfaceVariant,
                ),
                onTap: () => _showDoctorInfoDialog(context, doctor),
              );
            },
          ),
        ],
      ),
    );
  }

  void _showDoctorInfoDialog(BuildContext context, InactiveDoctorItem doctor) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.medical_information_outlined, size: 22),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                doctor.doctorName,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _DoctorInfoRow(
              icon: Icons.work_outline_rounded,
              label: 'Especialidad',
              value: doctor.specialty.isNotEmpty
                  ? doctor.specialty
                  : 'General',
            ),
            _DoctorInfoRow(
              icon: Icons.phone_outlined,
              label: 'Teléfono',
              value: (doctor.phone != null && doctor.phone!.isNotEmpty)
                  ? doctor.phone!
                  : 'No registrado',
            ),
            _DoctorInfoRow(
              icon: Icons.email_outlined,
              label: 'Correo',
              value: (doctor.email != null && doctor.email!.isNotEmpty)
                  ? doctor.email!
                  : 'No registrado',
            ),
            _DoctorInfoRow(
              icon: Icons.badge_outlined,
              label: 'Cédula / Registro',
              value: (doctor.cardId != null && doctor.cardId!.isNotEmpty)
                  ? doctor.cardId!
                  : 'No registrado',
            ),
            _DoctorInfoRow(
              icon: Icons.store_outlined,
              label: 'Sucursal de origen',
              value: doctor.originBranchName.isNotEmpty
                  ? doctor.originBranchName
                  : doctor.originBranch,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }
}

class _DoctorInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DoctorInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: ColorPalette.onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: ColorPalette.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  value,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
