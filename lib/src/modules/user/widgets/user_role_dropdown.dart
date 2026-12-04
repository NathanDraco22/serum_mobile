import 'package:material_ui/material_ui.dart';
import 'package:serum_business/serum_business.dart';

/// Campo desplegable para selección de rol clínico o administrativo.
class UserRoleDropdown extends StatelessWidget {
  final List<RoleInDb> roles;
  final RoleInDb? selectedRole;
  final ValueChanged<RoleInDb?> onChanged;
  final bool enabled;

  const UserRoleDropdown({
    super.key,
    required this.roles,
    required this.selectedRole,
    required this.onChanged,
    this.enabled = true,
  });

  List<RoleInDb> get _effectiveRoles {
    final result = <RoleInDb>[...roles];
    final selected = selectedRole;
    if (selected != null &&
        !result.any(
          (r) =>
              r.id == selected.id ||
              r.name.toLowerCase() == selected.name.toLowerCase(),
        )) {
      result.insert(0, selected);
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<RoleInDb>(
      initialValue: selectedRole,
      decoration: InputDecoration(
        labelText: 'Rol Clínico / Administrativo *',
        prefixIcon: const Icon(Icons.security_rounded),
        helperText: enabled ? null : 'No puedes cambiar tu propio rol',
      ),
      items: _effectiveRoles.map((r) {
        return DropdownMenuItem<RoleInDb>(
          value: r,
          child: Text('${r.name} (Nivel ${r.accessLevel})'),
        );
      }).toList(),
      onChanged: enabled ? onChanged : null,
      validator: (value) {
        if (value == null && roles.isNotEmpty) {
          return 'Selecciona un rol';
        }
        return null;
      },
    );
  }
}
