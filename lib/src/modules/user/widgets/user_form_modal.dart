import 'package:material_ui/material_ui.dart';
import 'package:serum_business/serum_business.dart';
import 'package:serum_mobile/config/app_theme.dart';
import 'package:serum_mobile/src/modules/user/widgets/user_branch_selector.dart';
import 'package:serum_mobile/src/modules/user/widgets/user_role_dropdown.dart';

class UserFormModal extends StatefulWidget {
  final List<RoleInDb> roles;
  final List<BranchInDb> branches;
  final UserInDb? user;
  final String? currentUserId;
  final Future<String?> Function(CreateUser newUser) onCreate;
  final Future<String?> Function(UpdateUser updateUser) onUpdate;

  const UserFormModal({
    super.key,
    required this.roles,
    required this.branches,
    this.user,
    this.currentUserId,
    required this.onCreate,
    required this.onUpdate,
  });

  bool get isEditing => user != null;

  static Future<void> show(
    BuildContext context, {
    required List<RoleInDb> roles,
    required List<BranchInDb> branches,
    UserInDb? user,
    String? currentUserId,
    required Future<String?> Function(CreateUser newUser) onCreate,
    required Future<String?> Function(UpdateUser updateUser) onUpdate,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => UserFormModal(
        roles: roles,
        branches: branches,
        user: user,
        currentUserId: currentUserId,
        onCreate: onCreate,
        onUpdate: onUpdate,
      ),
    );
  }

  @override
  State<UserFormModal> createState() => _UserFormModalState();
}

class _UserFormModalState extends State<UserFormModal> {
  final _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  bool _obscurePassword = true;
  bool _isActive = true;
  bool _isLoading = false;
  bool _showBranchError = false;
  String? _errorMessage;

  RoleInDb? _selectedRole;
  final Set<String> _selectedBranchIds = {};

  bool get _isEditing => widget.user != null;

  bool get _isSelf =>
      widget.user != null && widget.user!.id == widget.currentUserId;

  @override
  void initState() {
    super.initState();
    final user = widget.user;

    if (user != null) {
      _nameCtrl.text = user.name;
      _usernameCtrl.text = user.username;
      _emailCtrl.text = user.email ?? '';
      _phoneCtrl.text = user.phone ?? '';
      _isActive = user.isActive;

      final roleMatches = widget.roles.where(
        (r) => r.name.toLowerCase() == user.role.toLowerCase(),
      );
      if (roleMatches.isNotEmpty) {
        _selectedRole = roleMatches.first;
      } else {
        _selectedRole = RoleInDb(
          id: '__current__',
          name: user.role,
          accessLevel: user.accessLevel,
          createdAt: 0,
        );
      }

      if (user.branches.isEmpty) {
        _selectAllBranches();
      } else {
        final validIds = widget.branches.map((b) => b.id).toSet();
        _selectedBranchIds.addAll(user.branches.where(validIds.contains));
      }
    } else {
      if (widget.roles.isNotEmpty) {
        _selectedRole = widget.roles.first;
      }
      _selectAllBranches();
    }
  }

  void _selectAllBranches() {
    _selectedBranchIds
      ..clear()
      ..addAll(widget.branches.map((b) => b.id));
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (widget.branches.isNotEmpty && _selectedBranchIds.isEmpty) {
      setState(() => _showBranchError = true);
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _showBranchError = false;
    });

    final role = _selectedRole;
    final roleName = role?.name ?? 'Operador';
    final accessLevel = role?.accessLevel ?? 3;

    String? error;
    if (_isEditing) {
      error = await widget.onUpdate(
        UpdateUser(
          name: _nameCtrl.text.trim(),
          username: _usernameCtrl.text.trim().toLowerCase(),
          password: _passwordCtrl.text.isNotEmpty ? _passwordCtrl.text : null,
          email: _emailCtrl.text.trim(),
          phone: _phoneCtrl.text.trim(),
          role: _isSelf ? null : roleName,
          accessLevel: _isSelf ? null : accessLevel,
          branches: _selectedBranchIds.toList(),
          isActive: _isSelf ? null : _isActive,
        ),
      );
    } else {
      error = await widget.onCreate(
        CreateUser(
          name: _nameCtrl.text.trim(),
          username: _usernameCtrl.text.trim().toLowerCase(),
          password: _passwordCtrl.text,
          email: _emailCtrl.text.trim().isNotEmpty
              ? _emailCtrl.text.trim()
              : null,
          phone: _phoneCtrl.text.trim().isNotEmpty
              ? _phoneCtrl.text.trim()
              : null,
          role: roleName,
          accessLevel: accessLevel,
          branches: _selectedBranchIds.toList(),
          isActive: _isActive,
        ),
      );
    }

    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _errorMessage = error;
    });
    if (error == null) {
      Navigator.of(context).pop();
    }
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return null;
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegex.hasMatch(email)) {
      return 'Correo inválido';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: const BoxDecoration(
        color: ColorPalette.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 12,
        bottom: bottomInset + 20,
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.90,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: ColorPalette.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: ColorPalette.primary.withAlpha(20),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  _isEditing
                      ? Icons.manage_accounts_rounded
                      : Icons.person_add_rounded,
                  color: ColorPalette.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _isEditing
                      ? 'Editar Colaborador'
                      : 'Alta de Nuevo Colaborador',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const Divider(height: 16),
          Flexible(
            child: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_isSelf) ...[
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: ColorPalette.primary.withAlpha(15),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: ColorPalette.primary.withAlpha(45),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.info_outline_rounded,
                              size: 18,
                              color: ColorPalette.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Estás editando tu propia cuenta. Por seguridad no puedes cambiar tu rol ni desactivarla.',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: ColorPalette.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (_errorMessage != null) ...[
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: ColorPalette.error.withAlpha(15),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: ColorPalette.error.withAlpha(50),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.error_outline_rounded,
                              size: 18,
                              color: ColorPalette.error,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _errorMessage!,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: ColorPalette.error,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextFormField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Nombre Completo *',
                        prefixIcon: Icon(Icons.badge_outlined),
                        hintText: 'Ej. Dra. Martha Ruiz',
                      ),
                      validator: (value) {
                        final name = value?.trim() ?? '';
                        if (name.isEmpty) {
                          return 'Por favor ingresa el nombre';
                        }
                        if (name.length < 3) {
                          return 'Mínimo 3 caracteres';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _usernameCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Usuario *',
                              prefixIcon: Icon(Icons.alternate_email_rounded),
                              hintText: 'mruiz',
                            ),
                            validator: (value) {
                              final username = value?.trim() ?? '';
                              if (username.isEmpty) {
                                return 'Requerido';
                              }
                              if (username.contains(' ')) {
                                return 'Sin espacios';
                              }
                              if (!RegExp(
                                r'^[a-zA-Z0-9._-]+$',
                              ).hasMatch(username)) {
                                return 'Caracteres no válidos';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _passwordCtrl,
                            obscureText: _obscurePassword,
                            decoration: InputDecoration(
                              labelText: _isEditing
                                  ? 'Nueva Contraseña (Opcional)'
                                  : 'Contraseña *',
                              hintText: _isEditing
                                  ? 'Dejar en blanco para conservar'
                                  : null,
                              prefixIcon: const Icon(
                                Icons.lock_outline_rounded,
                              ),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  size: 18,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  });
                                },
                              ),
                            ),
                            validator: (value) {
                              if (!_isEditing && (value == null || value.isEmpty)) {
                                return 'Requerido';
                              }
                              if (value != null &&
                                  value.isNotEmpty &&
                                  value.length < 6) {
                                return 'Mín. 6 caracteres';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _emailCtrl,
                            keyboardType: TextInputType.emailAddress,
                            decoration: const InputDecoration(
                              labelText: 'Correo Electrónico',
                              prefixIcon: Icon(Icons.email_outlined),
                              hintText: 'mruiz@laboratorio.com',
                            ),
                            validator: _validateEmail,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _phoneCtrl,
                            keyboardType: TextInputType.phone,
                            decoration: const InputDecoration(
                              labelText: 'Teléfono',
                              prefixIcon: Icon(Icons.phone_outlined),
                              hintText: '5512345678',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    UserRoleDropdown(
                      roles: widget.roles,
                      selectedRole: _selectedRole,
                      enabled: !_isSelf,
                      onChanged: (role) =>
                          setState(() => _selectedRole = role),
                    ),
                    const SizedBox(height: 14),
                    UserBranchSelector(
                      branches: widget.branches,
                      selectedBranchIds: _selectedBranchIds,
                      hasError: _showBranchError,
                      onChanged: (updated) => setState(() {
                        _selectedBranchIds
                          ..clear()
                          ..addAll(updated);
                        if (updated.isNotEmpty) {
                          _showBranchError = false;
                        }
                      }),
                    ),
                    const SizedBox(height: 12),
                    Material(
                      color: Colors.transparent,
                      child: SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Usuario Activo para Operar',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          _isSelf
                              ? 'No puedes desactivar tu propia cuenta'
                              : 'Permitir inicio de sesión inmediato',
                          style: const TextStyle(fontSize: 12),
                        ),
                        value: _isActive,
                        onChanged: _isSelf
                            ? null
                            : (val) => setState(() => _isActive = val),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: ColorPalette.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: _isLoading ? null : _submit,
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    _isEditing
                        ? 'Guardar Cambios'
                        : 'Registrar Colaborador',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
