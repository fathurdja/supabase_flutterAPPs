import 'package:fintrackapp/data/models/report_model.dart';
import 'package:fintrackapp/data/models/transaction_model.dart';
import 'package:fintrackapp/providers/transaction_providers.dart';
import 'package:flutter/material.dart';

class ReportProvider with ChangeNotifier {
  ReportFilter _currentFilter = ReportFilter(
    period: FilterPeriod.monthly,
    selectedDate: DateTime.now(),
  );

  ReportFilter get currentFilter => _currentFilter;

  // Update filter
  void updateFilter(ReportFilter newFilter) {
    _currentFilter = newFilter;
    notifyListeners();
  }

  void setPeriod(FilterPeriod period) {
    _currentFilter = _currentFilter.copyWith(period: period);
    notifyListeners();
  }

  void setSelectedDate(DateTime date) {
    _currentFilter = _currentFilter.copyWith(selectedDate: date);
    notifyListeners();
  }

  void setCustomRange(DateTime startDate, DateTime endDate) {
    _currentFilter = _currentFilter.copyWith(
      period: FilterPeriod.custom,
      startDate: startDate,
      endDate: endDate,
    );
    notifyListeners();
  }

  // Generate report data berdasarkan filter
  ReportData generateReport(TransactionProvider txProvider) {
    final filteredTransactions = _filterTransactions(txProvider.transactions);

    double totalIncome = 0;
    double totalExpense = 0;
    Map<String, double> incomeByCategory = {};
    Map<String, double> expenseByCategory = {};

    for (var tx in filteredTransactions) {
      if (tx.isIncome) {
        totalIncome += tx.amount;
        incomeByCategory[tx.category] =
            (incomeByCategory[tx.category] ?? 0) + tx.amount;
      } else {
        totalExpense += tx.amount;
        expenseByCategory[tx.category] =
            (expenseByCategory[tx.category] ?? 0) + tx.amount;
      }
    }

    return ReportData(
      totalIncome: totalIncome,
      totalExpense: totalExpense,
      balance: totalIncome - totalExpense,
      transactions: filteredTransactions,
      incomeByCategory: incomeByCategory,
      expenseByCategory: expenseByCategory,
      filter: _currentFilter,
    );
  }

  // Filter transaksi berdasarkan periode
  List<TransactionModel> _filterTransactions(
    List<TransactionModel> transactions,
  ) {
    switch (_currentFilter.period) {
      case FilterPeriod.daily:
        return transactions.where((tx) {
          return _isSameDay(tx.date, _currentFilter.selectedDate);
        }).toList();

      case FilterPeriod.weekly:
        final startOfWeek = _getStartOfWeek(_currentFilter.selectedDate);
        final endOfWeek = startOfWeek.add(const Duration(days: 6));
        return transactions.where((tx) {
          return tx.date.isAfter(
                startOfWeek.subtract(const Duration(days: 1)),
              ) &&
              tx.date.isBefore(endOfWeek.add(const Duration(days: 1)));
        }).toList();

      case FilterPeriod.monthly:
        return transactions.where((tx) {
          return tx.date.year == _currentFilter.selectedDate.year &&
              tx.date.month == _currentFilter.selectedDate.month;
        }).toList();

      case FilterPeriod.yearly:
        return transactions.where((tx) {
          return tx.date.year == _currentFilter.selectedDate.year;
        }).toList();

      case FilterPeriod.custom:
        if (_currentFilter.startDate != null &&
            _currentFilter.endDate != null) {
          return transactions.where((tx) {
            return tx.date.isAfter(
                  _currentFilter.startDate!.subtract(const Duration(days: 1)),
                ) &&
                tx.date.isBefore(
                  _currentFilter.endDate!.add(const Duration(days: 1)),
                );
          }).toList();
        }
        return [];
    }
  }

  // Helper methods
  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  DateTime _getStartOfWeek(DateTime date) {
    return date.subtract(Duration(days: date.weekday - 1));
  }

  // Get formatted period title
  String getPeriodTitle() {
    switch (_currentFilter.period) {
      case FilterPeriod.daily:
        return _formatDate(_currentFilter.selectedDate);
      case FilterPeriod.weekly:
        final startOfWeek = _getStartOfWeek(_currentFilter.selectedDate);
        final endOfWeek = startOfWeek.add(const Duration(days: 6));
        return '${_formatShortDate(startOfWeek)} - ${_formatShortDate(endOfWeek)}';
      case FilterPeriod.monthly:
        return _formatMonth(_currentFilter.selectedDate);
      case FilterPeriod.yearly:
        return _currentFilter.selectedDate.year.toString();
      case FilterPeriod.custom:
        if (_currentFilter.startDate != null &&
            _currentFilter.endDate != null) {
          return '${_formatShortDate(_currentFilter.startDate!)} - ${_formatShortDate(_currentFilter.endDate!)}';
        }
        return 'Custom Range';
    }
  }

  String getPeriodLabel(FilterPeriod period) {
    switch (period) {
      case FilterPeriod.daily:
        return 'Harian';
      case FilterPeriod.weekly:
        return 'Mingguan';
      case FilterPeriod.monthly:
        return 'Bulanan';
      case FilterPeriod.yearly:
        return 'Tahunan';
      case FilterPeriod.custom:
        return 'Custom';
    }
  }

  // Formatting methods
  String _formatDate(DateTime date) {
    final months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _formatShortDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatMonth(DateTime date) {
    final months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return '${months[date.month - 1]} ${date.year}';
  }
}
