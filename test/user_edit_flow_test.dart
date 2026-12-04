import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:serum_business/serum_business.dart';
import 'package:serum_mobile/src/cubits/app_session_cubit/app_session_cubit.dart';
import 'package:serum_mobile/src/cubits/user_cubit/user_mobile_cubit.dart';
import 'package:serum_mobile/src/modules/user/widgets/user_card.dart';
import 'package:serum_mobile/src/modules/user/widgets/user_form_modal.dart';

class _FakeUsersRepository extends Fake implements UsersRepository {
  List<UserInDb> users = [];
  UpdateUser? lastUpdate;
  String? lastUpdatedUserId;
  Object? updateError;

  @override
  Stream<RepoEvent<UserInDb>> get eventStream => const Stream.empty();

  @override
  Future<List<UserInDb>> getAllUsers() async => users;

  @override
  Future<UserInDb?> getUserById(String userId) async {
    for (final user in users) {
      if (user.id == userId) return user;
    }
    return null;
  }

  @override
  Future<UserInDb?> updateUserById(String userId, UpdateUser user) async {
    lastUpdate = user;
    lastUpdatedUserId = userId;
    if (updateError != null) {
      throw updateError!;
    }

    final existing = users.firstWhere((u) => u.id == userId);
    final updated = UserInDb(
      id: existing.id,
      username: user.username ?? existing.username,
      name: user.name ?? existing.name,
      email: user.email ?? existing.email,
      phone: user.phone ?? existing.phone,
      role: user.role ?? existing.role,
      accessLevel: user.accessLevel ?? existing.accessLevel,
      branches: user.branches ?? existing.branches,
      isActive: user.isActive ?? existing.isActive,
      isInternal: existing.isInternal,
      createdAt: existing.createdAt,
    );
    users = [
      for (final item in users)
        if (item.id == userId) updated else item,
    ];
    return updated;
  }
}

class _FakeRolesRepository extends Fake implements RolesRepository {
  _FakeRolesRepository(this.rolesList);

  final List<RoleInDb> rolesList;

  @override
  Stream<RepoEvent<RoleInDb>> get eventStream => const Stream.empty();

  @override
  Future<List<RoleInDb>> getAllRoles() async => rolesList;
}

class _FakeBranchesRepository extends Fake implements BranchesRepository {
  _FakeBranchesRepository(this.branchesList);

  final List<BranchInDb> branchesList;

  @override
  Stream<RepoEvent<BranchInDb>> get eventStream => const Stream.empty();

  @override
  Future<List<BranchInDb>> getAllBranches() async => branchesList;
}

class _FakeAuthRepository extends Fake implements AuthRepository {
  bool logoutCalled = false;

  @override
  Future<void> logout() async {
    logoutCalled = true;
  }
}

class _FakeServinRepository extends Fake implements ServinRepository {}

class _TestAppSessionCubit extends AppSessionCubit {
  _TestAppSessionCubit({
    required super.authRepository,
    required super.branchesRepository,
    required super.usersRepository,
    required super.servinRepository,
  });

  void seed(AppSessionState nextState) => emit(nextState);
}

void main() {
  final roleAdmin = RoleInDb(
    id: 'role_admin',
    name: 'Admin',
    accessLevel: 5,
    createdAt: 1,
  );
  final roleOperator = RoleInDb(
    id: 'role_operator',
    name: 'Operador',
    accessLevel: 3,
    createdAt: 1,
  );
  final branch1 = BranchInDb(
    id: 'b1',
    name: 'Sucursal Central',
    address: 'Av. 1',
    phone: '111',
    createdAt: 1,
  );
  final branch2 = BranchInDb(
    id: 'b2',
    name: 'Sucursal Norte',
    address: 'Av. 2',
    phone: '222',
    createdAt: 1,
  );
  final baseUser = UserInDb(
    id: 'u1',
    username: 'mruiz',
    name: 'Dra. Martha Ruiz',
    email: 'mruiz@test.com',
    phone: '5551234567',
    role: 'Operador',
    accessLevel: 3,
    branches: ['b1'],
    createdAt: 1,
  );

  Widget buildModal({
    required Future<String?> Function(CreateUser) onCreate,
    required Future<String?> Function(UpdateUser) onUpdate,
    UserInDb? user,
    String? currentUserId,
  }) {
    return MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () => UserFormModal.show(
                context,
                roles: [roleAdmin, roleOperator],
                branches: [branch1, branch2],
                user: user,
                currentUserId: currentUserId,
                onCreate: onCreate,
                onUpdate: onUpdate,
              ),
              child: const Text('Abrir formulario'),
            ),
          ),
        ),
      ),
    );
  }

  group('UserFormModal', () {
    testWidgets('en edición precarga datos y envía un UpdateUser',
        (tester) async {
      UpdateUser? captured;

      await tester.pumpWidget(
        buildModal(
          user: baseUser,
          currentUserId: 'admin',
          onCreate: (_) async => null,
          onUpdate: (update) async {
            captured = update;
            return null;
          },
        ),
      );

      await tester.tap(find.text('Abrir formulario'));
      await tester.pumpAndSettle();

      expect(find.text('Editar Colaborador'), findsOneWidget);
      expect(find.text('Dra. Martha Ruiz'), findsOneWidget);
      expect(find.text('mruiz@test.com'), findsOneWidget);

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'Dra. Martha Ruiz López',
      );
      await tester.ensureVisible(find.text('Guardar Cambios'));
      await tester.tap(find.text('Guardar Cambios'));
      await tester.pumpAndSettle();

      expect(captured, isNotNull);
      expect(captured!.name, 'Dra. Martha Ruiz López');
      expect(captured!.role, 'Operador');
      expect(captured!.accessLevel, 3);
      expect(captured!.branches, ['b1']);
      expect(captured!.isActive, isTrue);
    });

    testWidgets('bloquea rol y estado al editar la propia cuenta',
        (tester) async {
      UpdateUser? captured;

      await tester.pumpWidget(
        buildModal(
          user: baseUser,
          currentUserId: baseUser.id,
          onCreate: (_) async => null,
          onUpdate: (update) async {
            captured = update;
            return null;
          },
        ),
      );

      await tester.tap(find.text('Abrir formulario'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Estás editando tu propia cuenta'),
        findsOneWidget,
      );
      final switchTile = tester.widget<SwitchListTile>(
        find.byType(SwitchListTile),
      );
      expect(switchTile.onChanged, isNull);
      final roleDropdown =
          tester.widget<DropdownButtonFormField<RoleInDb>>(
        find.byType(DropdownButtonFormField<RoleInDb>),
      );
      expect(roleDropdown.onChanged, isNull);

      await tester.ensureVisible(find.text('Guardar Cambios'));
      await tester.tap(find.text('Guardar Cambios'));
      await tester.pumpAndSettle();

      expect(captured, isNotNull);
      expect(captured!.role, isNull);
      expect(captured!.accessLevel, isNull);
      expect(captured!.isActive, isNull);
    });

    testWidgets('exige al menos una sucursal antes de guardar',
        (tester) async {
      var updateCalled = false;

      await tester.pumpWidget(
        buildModal(
          user: baseUser,
          currentUserId: 'admin',
          onCreate: (_) async => null,
          onUpdate: (_) async {
            updateCalled = true;
            return null;
          },
        ),
      );

      await tester.tap(find.text('Abrir formulario'));
      await tester.pumpAndSettle();

      // Deselecciona la única sucursal asignada.
      await tester.tap(find.text('Sucursal Central'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Guardar Cambios'));
      await tester.tap(find.text('Guardar Cambios'));
      await tester.pumpAndSettle();

      expect(updateCalled, isFalse);
      expect(
        find.text('Selecciona al menos una sucursal para el colaborador.'),
        findsOneWidget,
      );
    });
  });

  group('UserCard', () {
    testWidgets('muestra acciones para un usuario distinto', (tester) async {
      var editCalled = false;
      var toggleCalled = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: UserCard(
              user: baseUser,
              allBranches: [branch1, branch2],
              currentUserId: 'admin',
              onEdit: () => editCalled = true,
              onToggleActive: () => toggleCalled = true,
            ),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();

      expect(find.text('Editar'), findsOneWidget);
      expect(find.text('Desactivar'), findsOneWidget);

      await tester.tap(find.text('Editar'));
      await tester.pumpAndSettle();
      expect(editCalled, isTrue);
      expect(toggleCalled, isFalse);
    });

    testWidgets('oculta Desactivar en la propia cuenta', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: UserCard(
              user: baseUser,
              allBranches: [branch1, branch2],
              currentUserId: baseUser.id,
              onEdit: () {},
              onToggleActive: () {},
            ),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();

      expect(find.text('Editar'), findsOneWidget);
      expect(find.text('Desactivar'), findsNothing);
      expect(find.text('Tú'), findsOneWidget);
    });

    testWidgets('no muestra acciones para usuarios internos/root',
        (tester) async {
      final rootUser = UserInDb(
        id: 'root',
        username: 'Serum',
        name: 'Administrador Serum',
        role: 'Admin',
        accessLevel: 5,
        isInternal: true,
        createdAt: 1,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: UserCard(
              user: rootUser,
              allBranches: [branch1],
              currentUserId: 'admin',
              onEdit: () {},
              onToggleActive: () {},
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.more_vert), findsNothing);
    });
  });

  group('UserMobileCubit', () {
    late _FakeUsersRepository usersRepo;
    late UserMobileCubit cubit;

    setUp(() {
      usersRepo = _FakeUsersRepository()..users = [baseUser];
      cubit = UserMobileCubit(
        usersRepository: usersRepo,
        rolesRepository: _FakeRolesRepository([roleAdmin, roleOperator]),
        branchesRepository: _FakeBranchesRepository([branch1, branch2]),
      );
    });

    tearDown(() async {
      await cubit.close();
    });

    test('updateUser actualiza y emite mensaje de éxito', () async {
      await cubit.loadData();

      final error = await cubit.updateUser(
        baseUser.id,
        UpdateUser(name: 'Nombre Actualizado'),
      );

      expect(error, isNull);
      expect(usersRepo.lastUpdatedUserId, baseUser.id);
      expect(usersRepo.lastUpdate?.name, 'Nombre Actualizado');
      expect(cubit.state.actionSuccessMessage, contains('actualizado'));
      expect(cubit.state.errorMessage, isNull);
    });

    test('updateUser devuelve el error y lo publica en el estado', () async {
      await cubit.loadData();
      usersRepo.updateError = Exception('duplicado');

      final error = await cubit.updateUser(
        baseUser.id,
        UpdateUser(name: 'Nombre Duplicado'),
      );

      expect(error, contains('Error al actualizar usuario'));
      expect(cubit.state.errorMessage, contains('Error al actualizar usuario'));
    });

    test('setUserActive desactiva y emite mensaje', () async {
      await cubit.loadData();

      final error = await cubit.setUserActive(baseUser.id, false);

      expect(error, isNull);
      expect(usersRepo.lastUpdate?.isActive, isFalse);
      expect(cubit.state.actionSuccessMessage, contains('desactivado'));
    });
  });

  group('AppSessionCubit.refreshCurrentUser', () {
    final adminUser = UserInDb(
      id: 'supervisor_1',
      username: 'supervisor',
      name: 'Supervisora Clínica',
      role: 'Supervisor',
      accessLevel: 4,
      branches: ['b1'],
      createdAt: 1,
    );

    test('actualiza datos y reajusta la sucursal activa', () async {
      final usersRepo = _FakeUsersRepository();
      final branchesRepo = _FakeBranchesRepository([branch1, branch2]);
      final authRepo = _FakeAuthRepository();
      final cubit = _TestAppSessionCubit(
        authRepository: authRepo,
        branchesRepository: branchesRepo,
        usersRepository: usersRepo,
        servinRepository: _FakeServinRepository(),
      );

      final updatedUser = UserInDb(
        id: adminUser.id,
        username: adminUser.username,
        name: 'Supervisora Clínica Actualizada',
        role: 'Supervisor',
        accessLevel: 4,
        branches: ['b2'],
        createdAt: adminUser.createdAt,
      );
      usersRepo.users = [updatedUser];
      cubit.seed(
        AppSessionState(
          status: AppSessionStatus.authenticated,
          currentUser: adminUser,
          currentBranch: branch1,
          branches: [branch1, branch2],
        ),
      );

      await cubit.refreshCurrentUser();

      expect(cubit.state.status, AppSessionStatus.authenticated);
      expect(cubit.state.currentUser?.name, 'Supervisora Clínica Actualizada');
      expect(cubit.state.currentBranch?.id, 'b2');
      expect(cubit.state.branches.map((b) => b.id), ['b2']);
      expect(authRepo.logoutCalled, isFalse);

      await cubit.close();
    });

    test('cierra la sesión si la cuenta fue desactivada', () async {
      final usersRepo = _FakeUsersRepository();
      final branchesRepo = _FakeBranchesRepository([branch1]);
      final authRepo = _FakeAuthRepository();
      final cubit = _TestAppSessionCubit(
        authRepository: authRepo,
        branchesRepository: branchesRepo,
        usersRepository: usersRepo,
        servinRepository: _FakeServinRepository(),
      );

      final inactiveUser = UserInDb(
        id: adminUser.id,
        username: adminUser.username,
        name: adminUser.name,
        role: adminUser.role,
        accessLevel: adminUser.accessLevel,
        branches: adminUser.branches,
        isActive: false,
        createdAt: adminUser.createdAt,
      );
      usersRepo.users = [inactiveUser];
      cubit.seed(
        AppSessionState(
          status: AppSessionStatus.authenticated,
          currentUser: adminUser,
          currentBranch: branch1,
          branches: [branch1],
        ),
      );

      await cubit.refreshCurrentUser();

      expect(cubit.state.status, AppSessionStatus.unauthenticated);
      expect(cubit.state.currentUser, isNull);
      expect(authRepo.logoutCalled, isTrue);

      await cubit.close();
    });
  });
}
