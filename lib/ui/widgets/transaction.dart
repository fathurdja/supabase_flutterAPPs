import 'package:flutter/material.dart';
import '../../data/models/transaction_model.dart';

class TransactionCard extends StatelessWidget {
  final TransactionModel transaction;

  const TransactionCard({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        transaction.isIncome ? Icons.arrow_downward : Icons.arrow_upward,
        color: transaction.isIncome ? Colors.green : Colors.red,
      ),
      title: Text(transaction.category),
      subtitle: Text(transaction.note!),
      trailing: Text(
        "Rp ${transaction.amount.toStringAsFixed(0)}",
        style: TextStyle(
          color: transaction.isIncome ? Colors.green : Colors.red,
        ),
      ),
    );
  }
}
