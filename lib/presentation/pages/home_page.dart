import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../cubit/debt_cubit.dart';
import 'add_debt_page.dart';

class HomePage extends StatelessWidget {
  final currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  final dateFormat = DateFormat('dd MMM yyyy');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Manajemen Hutang"),
        centerTitle: true,
      ),
      body: BlocBuilder<DebtCubit, DebtState>(
        builder: (context, state) {
          final debts = state.debts;

          final total = debts.fold<double>(0, (sum, item) => sum + item.amount);

          final totalPaid = debts
              .where((e) => e.isPaid)
              .fold<double>(0, (sum, item) => sum + item.amount);

          return Column(
            children: [
              // 🔥 SUMMARY
              Container(
                margin: EdgeInsets.all(16),
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    colors: [Colors.blue, Colors.blueAccent],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Total Hutang",
                        style: TextStyle(color: Colors.white70)),
                    Text(
                      currencyFormat.format(total - totalPaid),
                      style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    ),
                    SizedBox(height: 10),
                    Text("Sudah Dibayar",
                        style: TextStyle(color: Colors.white70)),
                    Text(
                      currencyFormat.format(totalPaid),
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    ),
                  ],
                ),
              ),

              // 🔥 FILTER CHIP
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ChoiceChip(
                    label: Text("Semua"),
                    selected: state.status == DebtFilterStatus.all,
                    onSelected: (_) {
                      context
                          .read<DebtCubit>()
                          .setStatusFilter(DebtFilterStatus.all);
                    },
                  ),
                  SizedBox(width: 8),
                  ChoiceChip(
                    label: Text("Belum"),
                    selected: state.status == DebtFilterStatus.unpaid,
                    onSelected: (_) {
                      context
                          .read<DebtCubit>()
                          .setStatusFilter(DebtFilterStatus.unpaid);
                    },
                  ),
                  SizedBox(width: 8),
                  ChoiceChip(
                    label: Text("Lunas"),
                    selected: state.status == DebtFilterStatus.paid,
                    onSelected: (_) {
                      context
                          .read<DebtCubit>()
                          .setStatusFilter(DebtFilterStatus.paid);
                    },
                  ),
                ],
              ),

              // 🔥 FILTER TANGGAL
              TextButton.icon(
                onPressed: () async {
                  final range = await showDateRangePicker(
                    context: context,
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now(),
                  );

                  if (range != null) {
                    context
                        .read<DebtCubit>()
                        .setDateFilter(range.start, range.end);
                  }
                },
                icon: Icon(Icons.date_range),
                label: Text("Filter Tanggal"),
              ),

              TextButton(
                onPressed: () {
                  context.read<DebtCubit>().clearFilter();
                },
                child: Text("Reset Filter"),
              ),

              // 🔥 LIST
              Expanded(
                child: debts.isEmpty
                    ? Center(child: Text("Tidak ada data"))
                    : ListView.builder(
                        itemCount: debts.length,
                        itemBuilder: (_, i) {
                          final debt = debts[i];

                          return Card(
                            margin: EdgeInsets.all(10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: ListTile(
                              title: Text(debt.name),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(currencyFormat.format(debt.amount)),
                                  Text(dateFormat.format(debt.date)),
                                  if (debt.isPaid && debt.paidDate != null)
                                    Text(
                                      "Dibayar: ${dateFormat.format(debt.paidDate!)}",
                                      style: TextStyle(color: Colors.green),
                                    ),
                                ],
                              ),
                              trailing: IconButton(
                                icon: Icon(
                                  debt.isPaid
                                      ? Icons.check_circle
                                      : Icons.radio_button_unchecked,
                                  color:
                                      debt.isPaid ? Colors.green : Colors.grey,
                                ),
                                onPressed: () async {
                                  if (!debt.isPaid) {
                                    final picked = await showDatePicker(
                                      context: context,
                                      initialDate: DateTime.now(),
                                      firstDate: DateTime(2000),
                                      lastDate: DateTime.now(),
                                    );

                                    if (picked != null) {
                                      context.read<DebtCubit>().togglePaid(
                                            debt,
                                            paidDate: picked,
                                          );
                                    }
                                  } else {
                                    context.read<DebtCubit>().togglePaid(debt);
                                  }
                                },
                              ),
                            ),
                          );
                        },
                      ),
              ),
              SizedBox()
            ],
          );
        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddDebtPage(),
            ),
          );
        },
        icon: Icon(Icons.add),
        label: Text("Tambah"),
        elevation: 5,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }
}
