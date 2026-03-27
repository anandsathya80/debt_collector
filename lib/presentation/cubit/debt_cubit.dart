import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../data/datasources/debt_local_data_source.dart';
import '../../domain/entities/debt.dart';

enum DebtFilterStatus { all, paid, unpaid }

class DebtState {
  final List<Debt> debts;
  final DateTime? startDate;
  final DateTime? endDate;
  final DebtFilterStatus status;

  DebtState({
    required this.debts,
    this.startDate,
    this.endDate,
    this.status = DebtFilterStatus.all,
  });

  DebtState copyWith({
    List<Debt>? debts,
    DateTime? startDate,
    DateTime? endDate,
    DebtFilterStatus? status,
  }) {
    return DebtState(
      debts: debts ?? this.debts,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      status: status ?? this.status,
    );
  }
}

class DebtCubit extends Cubit<DebtState> {
  final DebtLocalDataSource dataSource;

  DebtCubit(this.dataSource) : super(DebtState(debts: []));

  Future<void> loadDebts() async {
    final allDebts = dataSource.getDebts();

    List<Debt> filtered = List.from(allDebts);

    // 🔥 FILTER STATUS
    if (state.status == DebtFilterStatus.paid) {
      filtered = filtered.where((e) => e.isPaid).toList();
    } else if (state.status == DebtFilterStatus.unpaid) {
      filtered = filtered.where((e) => !e.isPaid).toList();
    }

    // 🔥 FILTER TANGGAL
    if (state.startDate != null && state.endDate != null) {
      filtered = filtered.where((e) {
        return e.date.isAfter(state.startDate!) &&
            e.date.isBefore(state.endDate!);
      }).toList();
    }

    // 🔥 SORT TERBARU
    filtered.sort((a, b) => b.date.compareTo(a.date));

    emit(state.copyWith(debts: filtered));
  }

  void addDebt(String name, double amount) async {
    final debt = Debt(
      id: const Uuid().v4(),
      name: name,
      amount: amount,
      date: DateTime.now(),
      isPaid: false,
    );

    await dataSource.addDebt(debt);
    loadDebts();
  }

  void togglePaid(Debt debt, {DateTime? paidDate}) async {
    final updated = debt.copyWith(
      isPaid: !debt.isPaid,
      paidDate: !debt.isPaid ? paidDate : null,
    );

    await dataSource.updateDebt(updated);
    loadDebts();
  }

  void setStatusFilter(DebtFilterStatus status) {
    emit(state.copyWith(status: status));
    loadDebts();
  }

  void setDateFilter(DateTime start, DateTime end) {
    emit(state.copyWith(startDate: start, endDate: end));
    loadDebts();
  }

  void clearFilter() {
    emit(state.copyWith(
      startDate: null,
      endDate: null,
      status: DebtFilterStatus.all,
    ));
    loadDebts();
  }
}