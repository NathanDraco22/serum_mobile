import 'package:material_ui/material_ui.dart';
import 'package:serum_business/serum_business.dart';
import 'package:serum_mobile/config/app_theme.dart';

/// Selector múltiple de sucursales mediante FilterChips para el formulario de usuario.
class UserBranchSelector extends StatelessWidget {
  final List<BranchInDb> branches;
  final Set<String> selectedBranchIds;
  final ValueChanged<Set<String>> onChanged;
  final bool hasError;

  const UserBranchSelector({
    super.key,
    required this.branches,
    required this.selectedBranchIds,
    required this.onChanged,
    this.hasError = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Sucursales Autorizadas',
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: hasError && selectedBranchIds.isEmpty
                ? ColorPalette.error
                : ColorPalette.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        if (branches.isEmpty) ...[
          Text(
            'No hay sucursales registradas (se asignará global).',
            style: theme.textTheme.bodySmall?.copyWith(
              color: ColorPalette.onSurfaceVariant,
            ),
          ),
        ] else ...[
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: branches.map((b) {
              final isSelected = selectedBranchIds.contains(b.id);
              return FilterChip(
                label: Text(b.displayName),
                selected: isSelected,
                onSelected: (selected) {
                  final updated = Set<String>.from(selectedBranchIds);
                  if (selected) {
                    updated.add(b.id);
                  } else {
                    updated.remove(b.id);
                  }
                  onChanged(updated);
                },
              );
            }).toList(),
          ),
        ],
        if (hasError && selectedBranchIds.isEmpty) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 15,
                color: ColorPalette.error,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  'Selecciona al menos una sucursal para el colaborador.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: ColorPalette.error,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
