class Debt {
  final String id;
  final String name;
  final double amount;
  final DateTime date;
  final bool isPaid;
  final DateTime? paidDate; // 🔥 NEW

  Debt({
    required this.id,
    required this.name,
    required this.amount,
    required this.date,
    required this.isPaid,
    this.paidDate,
  });

  Debt copyWith({
    String? id,
    String? name,
    double? amount,
    DateTime? date,
    bool? isPaid,
    DateTime? paidDate,
  }) {
    return Debt(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      isPaid: isPaid ?? this.isPaid,
      paidDate: paidDate ?? this.paidDate,
    );
  }
}
