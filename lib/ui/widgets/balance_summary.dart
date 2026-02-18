import 'package:flutter/material.dart';

class BalanceSummary extends StatelessWidget {
  final double balance;
  final double income;
  final double expense;

  const BalanceSummary({
    super.key,
    required this.balance,
    required this.income,
    required this.expense,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text("Saldo: Rp ${balance.toStringAsFixed(0)}",
                style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text("Income: Rp ${income.toStringAsFixed(0)}",
                    style: const TextStyle(color: Colors.green)),
                Text("Expense: Rp ${expense.toStringAsFixed(0)}",
                    style: const TextStyle(color: Colors.red)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
