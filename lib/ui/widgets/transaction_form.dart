import 'package:fintrackapp/data/models/transaction_model.dart';
import 'package:fintrackapp/providers/transaction_providers.dart';
import 'package:fintrackapp/ui/screens/bottom_nav_screen.dart';
import 'package:fintrackapp/ui/screens/home_screen.dart';
import 'package:fintrackapp/utils/inputformatter.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class TransactionForm extends StatefulWidget {
  final bool isIncome;
  final bool showBudgetingType; // hanya untuk pengeluaran

  const TransactionForm({
    super.key,
    required this.isIncome,
    required this.showBudgetingType,
  });

  @override
  State<TransactionForm> createState() => _TransactionFormState();
}

class _TransactionFormState extends State<TransactionForm> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  String? budgetingType; // essential, wants, savings

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),

              const SizedBox(height: 20),

              // Input jumlah uang
              TextField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                inputFormatters: [RupiahInputFormatter()],
                decoration: const InputDecoration(
                  labelText: "Jumlah",
                  prefixIcon: Icon(Icons.money),
                ),
              ),

              const SizedBox(height: 20),

              // Input catatan (opsional)
              TextField(
                controller: _noteController,
                decoration: const InputDecoration(
                  labelText: "Catatan (opsional)",
                  prefixIcon: Icon(Icons.note),
                ),
              ),

              const SizedBox(height: 20),

              // Dropdown budgeting (hanya pengeluaran)
              if (widget.showBudgetingType) ...[
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: "Kategori Budgeting",
                    prefixIcon: Icon(Icons.category),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: "essential",
                      child: Text("Essential (50%) — kebutuhan wajib"),
                    ),
                    DropdownMenuItem(
                      value: "wants",
                      child: Text("Wants (30%) — keinginan"),
                    ),
                    DropdownMenuItem(
                      value: "savings",
                      child: Text("Savings / Investasi (20%)"),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() => budgetingType = value);
                  },
                ),
              ],

              const Spacer(),

              // Tombol submit
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(16),
                    backgroundColor:
                        widget.isIncome ? Colors.green : Colors.red,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _submit,
                  child: const Text(
                    "Simpan Transaksi",
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Icon(
          widget.isIncome ? Icons.trending_up : Icons.trending_down,
          size: 32,
          color: widget.isIncome ? Colors.green : Colors.red,
        ),
        const SizedBox(width: 12),
        Text(
          widget.isIncome ? "Transaksi Pemasukan" : "Transaksi Pengeluaran",
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  void _submit() async {
    if (_amountController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Jumlah tidak boleh kosong")),
      );
      return;
    }

    if (widget.showBudgetingType && budgetingType == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Pilih kategori budgeting")));
      return;
    }

    final provider = Provider.of<TransactionProvider>(context, listen: false);
    final double amount = _parseRupiah(_amountController.text);

    double needs = 0;
    double wants = 0;
    double savings = 0;

    // ============================
    // 1. Jika INCOME → bagi 50/30/20
    // ============================
    if (widget.isIncome) {
      needs = amount * 0.50;
      wants = amount * 0.30;
      savings = amount * 0.20;
    } else {
      // ============================
      // 2. Jika EXPENSE → cek limit budget
      // ============================

      final currentNeedsUsed = await provider.getTotalExpenseFor("essential");
      final currentWantsUsed = await provider.getTotalExpenseFor("wants");
      final currentSavingsUsed = await provider.getTotalExpenseFor("savings");

      final totalIncomeNeeds = await provider.getTotalIncomeNeeds();
      final totalIncomeWants = await provider.getTotalIncomeWants();
      final totalIncomeSavings = await provider.getTotalIncomeSavings();

      bool isAllowed = true;
      String errorMessage = "";

      switch (budgetingType) {
        case "essential":
          if (currentNeedsUsed + amount > totalIncomeNeeds) {
            isAllowed = false;
            errorMessage =
                "Pengeluaran melebihi batas NEEDS.\nBatas: ${totalIncomeNeeds.toStringAsFixed(0)}";
          }
          break;

        case "wants":
          if (currentWantsUsed + amount > totalIncomeWants) {
            isAllowed = false;
            errorMessage =
                "Pengeluaran melebihi batas WANTS.\nBatas: ${totalIncomeWants.toStringAsFixed(0)}";
          }
          break;

        case "savings":
          if (currentSavingsUsed + amount > totalIncomeSavings) {
            isAllowed = false;
            errorMessage =
                "Pengeluaran melebihi batas SAVINGS.\nBatas: ${totalIncomeSavings.toStringAsFixed(0)}";
          }
          break;
      }

      if (!isAllowed) {
        _showErrorPopup(errorMessage);
        return;
      }

      // pengeluaran: hanya salah satu kategori yang terisi
      if (budgetingType == "essential") needs = amount;
      if (budgetingType == "wants") wants = amount;
      if (budgetingType == "savings") savings = amount;
    }

    // ============================
    // 3. Buat objek transaksi
    // ============================
    final trx = TransactionModel(
      idTransaction: "",
      userId: 0,
      amount: amount,
      needs: needs,
      wants: wants,
      savings: savings,
      category: widget.isIncome ? "income" : budgetingType!,
      note: _noteController.text,
      date: DateTime.now(),
      isIncome: widget.isIncome,
      isDeleted: false,
      createdAt: DateTime.now(),
      isSynced: false,
    );

    // Simpan transaksi
    await provider.addTransaction(trx: trx);

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const BottomNavScreen()),
      (route) => false,
    );
  }

  void _showErrorPopup(String message) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Gagal Menambahkan Transaksi"),
          content: Text(message),
          actions: [
            TextButton(
              child: const Text("Ok"),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        );
      },
    );
  }

  double _parseRupiah(String value) {
    final clean = value.replaceAll(RegExp(r'[^0-9]'), '');
    return double.tryParse(clean) ?? 0;
  }
}
