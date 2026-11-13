import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:serum_business/serum_business.dart';
import 'package:serum_mobile/src/cubits/user_cubit/user_mobile_state.dart';

class UserMobileCubit extends Cubit<UserMobileState> {
  final UsersRepository usersRepository;
  final RolesRepository rolesRepository;
  final BranchesRepository branchesRepository;

  StreamSubscription? _usersSub;

  UserMobileCubit({
    required this.usersRepository,
    required this.rolesRepository,
    required this.branchesRepository,
  }) : super(const UserMobileState()) {
    loadData();
    _subscribeToEvents();
  }

  void _subscribeToEvents() {
    _usersSub = usersRepository.eventStream.listen((event) {
      loadData(showLoading: false);
    });
  }

  @override
  Future<void> close() {
    _usersSub?.cancel();
    return super.close();
  }

  Future<void> loadData({bool showLoading = true}) async {
    if (showLoading) {
      emit(state.copyWith(
        status: UserMobileStatus.loading,
        clearError: true,
      ));
    }

    try {
      final results = await Future.wait([
        usersRepository.getAllUsers(),
        rolesRepository.getAllRoles(),
        branchesRepository.getAllBranches(),
      ]);

      emit(state.copyWith(
        status: UserMobileStatus.success,
        users: results[0] as List<UserInDb>,
        roles: results[1] as List<RoleInDb>,
        branches: results[2] as List<BranchInDb>,
        clearError: true,
      ));
    } catch (e, stack) {
      debugPrint('[UserMobileCubit] Error al cargar colaboradores: $e\n$stack');
      emit(state.copyWith(
        status: UserMobileStatus.failure,
        errorMessage: 'Error al consultar colaboradores: $e',
      ));
    }
  }

  void setSearchQuery(String query) {
    emit(state.copyWith(searchQuery: query));
  }

  void setRoleFilter(String? role) {
    if (role == null) {
      emit(state.copyWith(clearRoleFilter: true));
    } else {
      emit(state.copyWith(selectedRoleFilter: role));
    }
  }

  Future<String?> createUser(CreateUser newUser) async {
    emit(state.copyWith(
      isSubmitting: true,
      clearError: true,
      clearActionSuccess: true,
    ));

    try {
      await usersRepository.createUser(newUser);
      emit(state.copyWith(
        isSubmitting: false,
        actionSuccessMessage: 'Usuario "${newUser.name}" creado correctamente',
      ));
      return null;
    } catch (e, stack) {
      debugPrint('[UserMobileCubit] Error al crear usuario: $e\n$stack');
      final message = 'Error al registrar usuario: $e';
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: message,
      ));
      return message;
    }
  }

  Future<String?> updateUser(String userId, UpdateUser user) async {
    emit(state.copyWith(
      isSubmitting: true,
      clearError: true,
      clearActionSuccess: true,
    ));

    try {
      final updated = await usersRepository.updateUserById(userId, user);
      if (updated == null) {
        const message = 'No se encontró el usuario a actualizar';
        emit(state.copyWith(
          isSubmitting: false,
          errorMessage: message,
        ));
        return message;
      }
      emit(state.copyWith(
        isSubmitting: false,
        actionSuccessMessage:
            'Usuario "${updated.name}" actualizado correctamente',
      ));
      return null;
    } catch (e, stack) {
      debugPrint('[UserMobileCubit] Error al actualizar usuario: $e\n$stack');
      final message = 'Error al actualizar usuario: $e';
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: message,
      ));
      return message;
    }
  }

  Future<String?> setUserActive(String userId, bool isActive) async {
    emit(state.copyWith(
      isSubmitting: true,
      clearError: true,
      clearActionSuccess: true,
    ));

    try {
      final updated = await usersRepository.updateUserById(
        userId,
        UpdateUser(isActive: isActive),
      );
      if (updated == null) {
        const message = 'No se encontró el usuario a actualizar';
        emit(state.copyWith(
          isSubmitting: false,
          errorMessage: message,
        ));
        return message;
      }
      emit(state.copyWith(
        isSubmitting: false,
        actionSuccessMessage: isActive
            ? 'Usuario "${updated.name}" reactivado correctamente'
            : 'Usuario "${updated.name}" desactivado correctamente',
      ));
      return null;
    } catch (e, stack) {
      debugPrint(
        '[UserMobileCubit] Error al cambiar estado del usuario: $e\n$stack',
      );
      final message = isActive
          ? 'Error al reactivar usuario: $e'
          : 'Error al desactivar usuario: $e';
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: message,
      ));
      return message;
    }
  }

  void clearMessages() {
    emit(state.copyWith(
      clearError: true,
      clearActionSuccess: true,
    ));
  }
}
