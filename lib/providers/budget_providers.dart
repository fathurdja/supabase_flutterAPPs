import 'package:flutter/material.dart';

class BudgetProvider with ChangeNotifier {
  double _monthlyLimit = 0;
  double _spent = 0;

  double get monthlyLimit => _monthlyLimit;
  double get spent => _spent;

  void setBudget(double value) {
    _monthlyLimit = value;
    notifyListeners();
  }

  void updateSpent(double value) {
    _spent += value;
    notifyListeners();
  }

  double get percentageUsed {
    if (_monthlyLimit == 0) return 0;
    return (_spent / _monthlyLimit).clamp(0, 1);
  }
}
