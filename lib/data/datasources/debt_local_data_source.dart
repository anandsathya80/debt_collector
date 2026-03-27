import 'package:debt_collector/domain/entities/debt.dart';
import 'package:hive_flutter/hive_flutter.dart';

class DebtLocalDataSource {
  final box = Hive.box('debts');

  List<Debt> getDebts() {
    return box.values.map((e) {
      final map = Map<String, dynamic>.from(e);

      return Debt(
        id: map['id'],
        name: map['name'],
        amount: map['amount'],
        date: DateTime.parse(map['date']),
        isPaid: map['isPaid'],
        paidDate:
            map['paidDate'] != null ? DateTime.parse(map['paidDate']) : null,
      );
    }).toList();
  }

  Future<void> addDebt(Debt debt) async {
    await box.put(debt.id, {
      'id': debt.id,
      'name': debt.name,
      'amount': debt.amount,
      'date': debt.date.toIso8601String(),
      'isPaid': debt.isPaid,
      'paidDate': debt.paidDate?.toIso8601String(),
    });
  }

  Future<void> deleteDebt(String id) async {
    await box.delete(id);
  }

  Future<void> updateDebt(Debt debt) async {
    await addDebt(debt);
  }
}
