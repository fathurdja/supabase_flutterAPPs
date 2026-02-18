// Enum untuk filter periode
import 'package:fintrackapp/data/models/transaction_model.dart';

enum FilterPeriod { daily, weekly, monthly, yearly, custom }


class ReportFilter {
  final FilterPeriod period;
  final DateTime selectedDate;
  final DateTime? startDate;
  final DateTime? endDate;

  ReportFilter({
    required this.period,
    required this.selectedDate,
    this.startDate,
    this.endDate,
  });

  ReportFilter copyWith({
    FilterPeriod? period,
    DateTime? selectedDate,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return ReportFilter(
      period: period ?? this.period,
      selectedDate: selectedDate ?? this.selectedDate,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
    );
  }
}

class ReportData {
  final double totalIncome;
  final double totalExpense;
  final double balance;
  final List<TransactionModel> transactions;
  final Map<String, double> incomeByCategory;
  final Map<String, double> expenseByCategory;
  final ReportFilter filter;

  ReportData({
    required this.totalIncome,
    required this.totalExpense,
    required this.balance,
    required this.transactions,
    required this.incomeByCategory,
    required this.expenseByCategory,
    required this.filter,
  });
  double get incomePercentage {
    final total = totalIncome + totalExpense;
    return total > 0 ? (totalIncome / total * 100) : 0.0;
  }

  double get expensePercentage {
    final total = totalIncome + totalExpense;
    return total > 0 ? (totalExpense / total * 100) : 0.0;
  }

  bool get hasData => totalIncome > 0 || totalExpense > 0;
}
