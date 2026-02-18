import 'package:fintrackapp/data/models/user_model.dart';
import 'package:fintrackapp/providers/budget_providers.dart';
import 'package:fintrackapp/providers/transaction_providers.dart';
import 'package:fintrackapp/providers/user_provider.dart';
import 'package:fintrackapp/ui/screens/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    Future.microtask(
      () =>
          Provider.of<TransactionProvider>(
            context,
            listen: false,
          ).loadLocalTransactions(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final txProvider = Provider.of<TransactionProvider>(context);
    final budgetProvider = Provider.of<BudgetProvider>(context);
    final theme = Theme.of(context);

    final totalIncome = txProvider.totalIncome;
    final totalExpense = txProvider.totalExpense;
    final balance = txProvider.balance;

    final actualNeedsExpense = txProvider.actualNeedsExpense;
    final actualWantsExpense = txProvider.actualWantsExpense;
    final actualSavingsExpense = txProvider.actualSavingsExpense;
    // Kalkulasi 50/30/20
    final needsBudgetIdeal = totalIncome * 0.50;
    final wantsBudgetIdeal = totalIncome * 0.30;
    final savingsBudgetIdeal = totalIncome * 0.20;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF2E4D3A), // dark olive green
            Color(0xFF1A1F1A), // dark charcoal
          ],
        ),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Welcome Header
                _buildWelcomeSection(context),
                const SizedBox(height: 18),

                _build503020SectionBaru(
                  totalIncome,
                  actualNeedsExpense,
                  actualWantsExpense,
                  actualSavingsExpense,
                  needsBudgetIdeal,
                  wantsBudgetIdeal,
                  savingsBudgetIdeal,
                  theme,
                ),
                const SizedBox(height: 18),

                _buildStatisticsCards(totalIncome, totalExpense, theme),
                const SizedBox(height: 15),
                _buildBalanceCard(balance, theme),
                _buildBudgetWarning(budgetProvider, theme),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeSection(BuildContext context) {
    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        final profile = userProvider.userProfile;
        final displayName = profile?.name ?? "Pengguna";

        return Row(
          children: [
            // Avatar
            CircleAvatar(
              radius: 28,
              backgroundColor: Colors.grey.shade200,
              backgroundImage: _getAvatarImageProvider(profile),
              child:
                  _getAvatarImageProvider(profile) == null
                      ? const Icon(Icons.person, size: 32, color: Colors.grey)
                      : null,
            ),
            const SizedBox(width: 16),

            // Greeting + Name
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Selamat Datang 👋",
                    style: TextStyle(fontSize: 14, color: Colors.white),
                  ),
                  Text(
                    displayName,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            // Settings Icon
            IconButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SettingsScreen(),
                  ),
                );
              },
              icon: Icon(Icons.settings, color: Colors.grey.shade600),
            ),
          ],
        );
      },
    );
  }

  ImageProvider? _getAvatarImageProvider(AppUser? profile) {
    if (profile?.avatarUrl != null) {
      return NetworkImage(profile!.avatarUrl!);
    }
    return null;
  }

  Widget _buildStatisticsCards(
    double totalIncome,
    double totalExpense,

    ThemeData theme,
  ) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            "Total Pemasukan Bulan Ini",
            totalIncome,
            Icons.trending_up,
            Colors.green.shade600,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            "Total Pengeluaran Bulan Ini",
            totalExpense,
            Icons.trending_down,
            Colors.red.shade600,
          ),
        ),

        // Full-width Card: Total Saldo
      ],
    );
  }

  Widget _buildStatCard(
    String title,
    double amount,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 0,
      color: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.white.withOpacity(0.25), width: 1),
      ),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.18),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.15), width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ICON + TITLE
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.25),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // AMOUNT
            Text(
              "Rp ${_formatCurrency(amount)}",
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBudgetWarning(BudgetProvider budgetProvider, ThemeData theme) {
    if (budgetProvider.percentageUsed < 0.9) return const SizedBox.shrink();

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [Colors.red.shade50, Colors.red.shade100.withOpacity(0.5)],
          ),
          border: Border.all(color: Colors.red.shade200, width: 1),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.warning_rounded,
                color: Colors.red.shade700,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Peringatan Budget!",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.red.shade700,
                    ),
                  ),
                  Text(
                    "Pengeluaran sudah ${(budgetProvider.percentageUsed * 100).toStringAsFixed(0)}% dari budget",
                    style: TextStyle(fontSize: 12, color: Colors.red.shade600),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBalanceCard(double balance, ThemeData theme) {
    final isPositive = balance >= 0;

    return Card(
      elevation: 0,
      color: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.18), // ABU² TRANSPARAN
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.15), width: 1),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.account_balance_wallet,
                color: isPositive ? Colors.white : Colors.red.shade100,
                size: 30,
              ),
            ),
            const SizedBox(width: 16),

            // TEXT
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Sisa Keuangan",
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.85),
                  ),
                ),
                Text(
                  "Rp ${_formatCurrency(balance)}",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatCurrency(double amount) {
    return amount
        .toStringAsFixed(0)
        .replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
  }

  Widget _build503020SectionBaru(
    double totalIncome,
    double actualNeeds,
    double actualWants,
    double actualSavings,
    double idealNeeds,
    double idealWants,
    double idealSavings,
    ThemeData theme,
  ) {
    return Card(
      elevation: 0,
      color: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.18),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.15), width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            const SizedBox(height: 10),

            // 50%
            _build503020ListItem(
              "50% • Kebutuhan",
              actualNeeds,
              idealNeeds,
              Colors.blue.shade700,
              Icons.shopping_basket,
            ),

            const SizedBox(height: 14),

            // 30%
            _build503020ListItem(
              "30% • Keinginan",
              actualWants,
              idealWants,
              Colors.orange.shade700,
              Icons.favorite,
            ),

            const SizedBox(height: 14),

            // 20%
            _build503020ListItem(
              "20% • Tabungan",
              actualSavings,
              idealSavings,
              Colors.green.shade700,
              Icons.savings,
            ),
          ],
        ),
      ),
    );
  }

  Widget _build503020ListItem(
    String title,
    double actual,
    double ideal,
    Color color,
    IconData icon,
  ) {
    double remaining = ideal - actual;
    bool isExceeded = remaining < 0;

    double percentage = (actual / ideal).clamp(0, 1);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Icon Section
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 26),
        ),

        const SizedBox(width: 14),

        // Text Section
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title & Status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 6),

              // Actual Spent
              Text(
                "Total Alokasi: Rp ${_formatCurrency(ideal)}",
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),

              // Ideal / Limit
              Text(
                "Terpakai: Rp ${_formatCurrency(actual)}",
                style: const TextStyle(fontSize: 12, color: Colors.white70),
              ),

              const SizedBox(height: 8),

              // Progress Bar
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  minHeight: 8,
                  value: percentage,
                  backgroundColor: Colors.white.withOpacity(0.2),
                  valueColor: AlwaysStoppedAnimation(
                    isExceeded ? Colors.redAccent : Colors.white,
                  ),
                ),
              ),

              const SizedBox(height: 6),

              // Remaining Text
              Text(
                isExceeded
                    ? "Sisa : Rp ${_formatCurrency(remaining.abs())}"
                    : "Sisa : Rp ${_formatCurrency(remaining)}",
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: isExceeded ? Colors.redAccent : Colors.greenAccent,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
