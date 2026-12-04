import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:serum_business/serum_business.dart';
import 'package:serum_mobile/src/cubits/report_cubit/report_mobile_state.dart';

class ReportMobileCubit extends Cubit<ReportMobileState> {
  final ReportsRepository reportsRepository;

  /// El backend interpreta `limit <= 0` como "sin límite".
  static const int _noLimit = 0;

  ReportMobileCubit({
    required this.reportsRepository,
    String? initialBranchId,
  }) : super(ReportMobileState(branchId: initialBranchId)) {
    initDefaultPeriod();
  }

  void updateBranchFilter(String? branchId) {
    emit(state.copyWith(
      branchId: branchId,
      clearBranchId: branchId == null,
      clearReports: true,
    ));
    loadReports();
  }

  void changeTab(ReportMobileTab tab) {
    if (state.activeTab == tab) return;
    emit(state.copyWith(activeTab: tab));
    if (!state.hasDataForActiveTab) {
      loadReports();
    }
  }

  void initDefaultPeriod() {
    setFilter(ReportTimeFilter.today);
  }

  void setFilter(
    ReportTimeFilter filter, {
    DateTime? customStart,
    DateTime? customEnd,
  }) {
    final now = DateTime.now();
    late DateTime startDateTime;
    late DateTime endDateTime;

    switch (filter) {
      case ReportTimeFilter.today:
        startDateTime = DateTime(now.year, now.month, now.day, 0, 0, 0);
        endDateTime = DateTime(now.year, now.month, now.day, 23, 59, 59, 999);
        break;

      case ReportTimeFilter.yesterday:
        final yesterday = now.subtract(const Duration(days: 1));
        startDateTime = DateTime(yesterday.year, yesterday.month, yesterday.day, 0, 0, 0);
        endDateTime = DateTime(yesterday.year, yesterday.month, yesterday.day, 23, 59, 59, 999);
        break;

      case ReportTimeFilter.thisWeek:
        final monday = now.subtract(Duration(days: now.weekday - 1));
        startDateTime = DateTime(monday.year, monday.month, monday.day, 0, 0, 0);
        final sunday = monday.add(const Duration(days: 6));
        endDateTime = DateTime(sunday.year, sunday.month, sunday.day, 23, 59, 59, 999);
        break;

      case ReportTimeFilter.thisMonth:
        startDateTime = DateTime(now.year, now.month, 1, 0, 0, 0);
        endDateTime = DateTime(now.year, now.month + 1, 0, 23, 59, 59, 999);
        break;

      case ReportTimeFilter.custom:
        if (customStart != null && customEnd != null) {
          startDateTime = DateTime(
            customStart.year,
            customStart.month,
            customStart.day,
            0,
            0,
            0,
          );
          endDateTime = DateTime(
            customEnd.year,
            customEnd.month,
            customEnd.day,
            23,
            59,
            59,
            999,
          );
        } else {
          startDateTime = DateTime(now.year, now.month, now.day, 0, 0, 0);
          endDateTime = DateTime(now.year, now.month, now.day, 23, 59, 59, 999);
        }
        break;
    }

    emit(state.copyWith(
      timeFilter: filter,
      startDate: startDateTime.millisecondsSinceEpoch,
      endDate: endDateTime.millisecondsSinceEpoch,
      clearReports: true,
    ));

    loadReports();
  }

  Future<T?> _tryLoad<T>(
    Future<T> Function() loader,
    String label,
    List<String> errors,
  ) async {
    try {
      return await loader();
    } catch (e, stack) {
      debugPrint('[ReportMobileCubit] Error en $label: $e\n$stack');
      errors.add('$label: $e');
      return null;
    }
  }

  Future<void> loadReports() async {
    emit(state.copyWith(
      status: ReportStatus.loading,
      errorMessage: null,
    ));

    final errors = <String>[];
    final financialFuture = _tryLoad(
      () => reportsRepository.getFinancialReport(
        startDate: state.startDate,
        endDate: state.endDate,
        branchId: state.branchId,
      ),
      'Finanzas',
      errors,
    );
    final volumeFuture = _tryLoad(
      () => reportsRepository.getLabTestsVolumeReport(
        startDate: state.startDate,
        endDate: state.endDate,
        branchId: state.branchId,
        limit: _noLimit,
      ),
      'Exámenes',
      errors,
    );
    final shiftsFuture = _tryLoad(
      () => reportsRepository.getShiftsAuditReport(
        startDate: state.startDate,
        endDate: state.endDate,
        branchId: state.branchId,
      ),
      'Turnos',
      errors,
    );
    final topDoctorsFuture = _tryLoad(
      () => reportsRepository.getTopDoctorsReport(
        startDate: state.startDate,
        endDate: state.endDate,
        branchId: state.branchId,
        limit: _noLimit,
      ),
      'Top Médicos',
      errors,
    );
    final pendingFuture = _tryLoad(
      () => reportsRepository.getPendingBalancesReport(
        startDate: state.startDate,
        endDate: state.endDate,
        branchId: state.branchId,
      ),
      'Saldos',
      errors,
    );
    final inactiveDoctorsFuture = _tryLoad(
      () => reportsRepository.getDoctorsWithoutOrdersReport(
        startDate: state.startDate,
        endDate: state.endDate,
        branchId: state.branchId,
      ),
      'Médicos sin Órdenes',
      errors,
    );

    final financial = await financialFuture;
    final volume = await volumeFuture;
    final shifts = await shiftsFuture;
    final topDoctors = await topDoctorsFuture;
    final pending = await pendingFuture;
    final inactiveDoctors = await inactiveDoctorsFuture;

    final anySucceeded =
        financial != null ||
        volume != null ||
        shifts != null ||
        topDoctors != null ||
        pending != null ||
        inactiveDoctors != null;

    if (!anySucceeded) {
      emit(state.copyWith(
        status: ReportStatus.failure,
        errorMessage: 'Error al consultar reportes: ${errors.join(' | ')}',
      ));
      return;
    }

    emit(state.copyWith(
      status: ReportStatus.success,
      financialReport: financial,
      volumeReport: volume,
      shiftsReport: shifts,
      topDoctorsReport: topDoctors,
      pendingBalancesReport: pending,
      doctorsWithoutOrdersReport: inactiveDoctors,
    ));
  }
}
