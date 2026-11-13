import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:serum_business/serum_business.dart';

import 'app_settings_state.dart';

/// Configuración global de solo lectura para Serum Mobile.
///
/// Mobile no edita la configuración; solo consume la moneda vigente que
/// administra la app de escritorio a través del backend.
class AppSettingsCubit extends Cubit<AppSettingsState> {
  final AppSettingsRepository appSettingsRepository;

  AppSettingsCubit(this.appSettingsRepository) : super(AppSettingsInitial()) {
    NumberFormatter.configureCurrencyResolver(() => currency);
  }

  AppSettingModel? get currentSettings {
    final s = state;
    if (s is AppSettingsLoaded) return s.settings;
    if (s is AppSettingsError) return s.lastSettings;
    return appSettingsRepository.currentAppSettings;
  }

  AppCurrency get currency => currentSettings?.currency ?? AppCurrency.nio;

  Future<void> loadSettings() async {
    emit(AppSettingsLoading());
    try {
      final settings = await appSettingsRepository.getCurrentAppSettings();
      emit(AppSettingsLoaded(settings));
    } catch (e) {
      emit(AppSettingsError(e.toString()));
    }
  }

  void reset() {
    appSettingsRepository.clearCache();
    emit(AppSettingsInitial());
  }

  @override
  Future<void> close() async {
    NumberFormatter.configureCurrencyResolver(null);
    await super.close();
  }
}
