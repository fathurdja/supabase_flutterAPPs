import 'package:fintrackapp/providers/budget_providers.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  final _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final budgetProvider = Provider.of<BudgetProvider>(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text("Atur Budget"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),

      // 🔥 BACKGROUND GRADIENT DARK + PASTEL
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF2E4D3A), // dark olive green
              Color(0xFF1A1F1A), // dark forest black
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),

        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🟣 TEXTFIELD DARK MODE
              TextField(
                controller: _controller,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: "Limit Bulanan",
                  labelStyle: TextStyle(color: Colors.white.withOpacity(0.8)),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.07),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                      color: Colors.white.withOpacity(0.7),
                      width: 1.3,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                      color: Colors.white.withOpacity(0.3),
                      width: 1,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // 🟢 BUTTON PASTEL
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFA4D4AE), // pastel green
                    foregroundColor: Colors.black87,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    final val = double.tryParse(_controller.text) ?? 0;
                    budgetProvider.setBudget(val);
                  },
                  child: const Text(
                    "Simpan",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // 🟡 PROGRESS LABEL
              Text(
                "Penggunaan Budget",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white.withOpacity(0.95),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),

              // 🟦 PROGRESS BAR DARK + PASTEL
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: budgetProvider.percentageUsed,
                  minHeight: 12,
                  backgroundColor: Colors.white.withOpacity(0.12),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    _progressColor(budgetProvider.percentageUsed),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              // 📝 PERSENTASE
              Text(
                "Terpakai: ${(budgetProvider.percentageUsed * 100).toStringAsFixed(1)}%",
                style: TextStyle(
                  color: Colors.white.withOpacity(0.85),
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 🟢 Warna progress bar berubah sesuai level pemakaian
  Color _progressColor(double value) {
    if (value < 0.5) return const Color(0xFFA4D4AE); // pastel green
    if (value < 0.8) return const Color(0xFFF2C97D); // pastel yellow
    return const Color(0xFFF28B82); // pastel red (warning)
  }
}
