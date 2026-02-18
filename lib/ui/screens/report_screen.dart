import 'package:fintrackapp/data/models/report_model.dart';
import 'package:fintrackapp/providers/report_provider.dart';
import 'package:fintrackapp/providers/transaction_providers.dart';
import 'package:fintrackapp/ui/widgets/currency_formatter.dart';
import 'package:fintrackapp/ui/widgets/date_formatters.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pie_chart/pie_chart.dart';

/// ReportScreen - Dark mode + pastel accents
/// Palette used:
/// - Dark background: #121212 / #1E1E1E
/// - Card surface: #1E1E1E (slightly lighter)
/// - Pastel accents: green(#95D5B2), yellow(#FFE8A3), coral(#F6B88A), blue(#A8C5E8)
const Color _darkBgTop = Color(0xFF2E3B32); // optional olive top tint
const Color _darkBgBottom = Color(0xFF121212);
const Color _cardSurface = Color(0xFF1E1E1E);
const Color _mutedBorder = Color(0xFFFFFFFF);
const Color _pastelGreen = Color(0xFF95D5B2);
const Color _pastelYellow = Color(0xFFFFE8A3);
const Color _pastelCoral = Color(0xFFF6B88A);
const Color _pastelBlue = Color(0xFFA8C5E8);

class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan Keuangan'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF2E4D3A), // dark olive green
              Color(0xFF1A1F1A),
            ], // dark charcoal],
          ),
        ),
        child: SafeArea(
          child: Consumer2<ReportProvider, TransactionProvider>(
            builder: (context, reportProvider, txProvider, child) {
              final reportData = reportProvider.generateReport(txProvider);

              return SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Filter Summary
                      ReportFilterSummaryCard(
                        filter: reportData.filter,
                        periodTitle: reportProvider.getPeriodTitle(),
                        onEditPressed: () => _showFilterDialog(context),
                      ),
                      const SizedBox(height: 20),

                      // Overview Cards
                      ReportOverviewCards(reportData: reportData),
                      const SizedBox(height: 20),

                      // Charts Section
                      if (reportData.hasData) ...[
                        ReportChartSection(reportData: reportData),
                        const SizedBox(height: 20),
                      ],

                      // Category Breakdown
                      ReportCategoryBreakdown(reportData: reportData),
                      const SizedBox(height: 20),

                      // Recent Transactions
                      ReportTransactionsList(reportData: reportData),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  void _showFilterDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const ReportFilterDialog(),
    );
  }
}

// Filter Summary Card
class ReportFilterSummaryCard extends StatelessWidget {
  final ReportFilter filter;
  final String periodTitle;
  final VoidCallback onEditPressed;

  const ReportFilterSummaryCard({
    super.key,
    required this.filter,
    required this.periodTitle,
    required this.onEditPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: _cardSurface.withOpacity(0.85),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _mutedBorder.withOpacity(0.06), width: 1),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.04),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.analytics, color: Colors.white, size: 32),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Periode Laporan',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                  Text(
                    periodTitle,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    filter.period.name.toUpperCase(),
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onEditPressed,
              icon: const Icon(Icons.edit, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}

class ReportOverviewCards extends StatelessWidget {
  final ReportData reportData;

  const ReportOverviewCards({super.key, required this.reportData});

  @override
  Widget build(BuildContext context) {
    // Use GridView responsive: if width small, reduce crossAxisCount
    final width = MediaQuery.sizeOf(context).width;
    final crossAxis = width < 600 ? 3 : 3;

    return GridView.count(
      crossAxisCount: crossAxis,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 0.78,
      children: [
        ReportOverviewCard(
          title: 'Pemasukan',
          amount: reportData.totalIncome,
          icon: Icons.trending_up,
          color: _pastelGreen,
        ),
        ReportOverviewCard(
          title: 'Pengeluaran',
          amount: reportData.totalExpense,
          icon: Icons.trending_down,
          color: _pastelCoral,
        ),
        ReportOverviewCard(
          title: 'Saldo',
          amount: reportData.balance,
          icon: Icons.account_balance_wallet,
          color: reportData.balance >= 0 ? _pastelBlue : _pastelCoral,
        ),
      ],
    );
  }
}

class ReportOverviewCard extends StatelessWidget {
  final String title;
  final double amount;
  final IconData icon;
  final Color color;

  const ReportOverviewCard({
    super.key,
    required this.title,
    required this.amount,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: _cardSurface.withOpacity(0.75),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _mutedBorder.withOpacity(0.06)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Colors.white.withOpacity(0.9),
              ),
            ),
            const SizedBox(height: 11),
            Text(
              'Rp ${CurrencyFormatter.format(amount)}',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: color,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// Chart Section
class ReportChartSection extends StatelessWidget {
  final ReportData reportData;

  const ReportChartSection({super.key, required this.reportData});

  @override
  Widget build(BuildContext context) {
    final chartData = <String, double>{
      'Pemasukan': reportData.totalIncome,
      'Pengeluaran': reportData.totalExpense,
    };

    final colors = [_pastelGreen, _pastelCoral];

    return Card(
      elevation: 0,
      color: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: _cardSurface.withOpacity(0.78),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _mutedBorder.withOpacity(0.05)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Distribusi Keuangan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white.withOpacity(0.95),
              ),
            ),
            const SizedBox(height: 20),

            PieChart(
              dataMap: chartData,
              chartType: ChartType.ring,
              baseChartColor: Colors.white10,
              colorList: colors,
              chartRadius: MediaQuery.sizeOf(context).width / 3.5,
              ringStrokeWidth: 22,
              chartValuesOptions: const ChartValuesOptions(
                showChartValues: false,
              ),
              legendOptions: const LegendOptions(showLegends: false),
            ),
            const SizedBox(height: 20),

            // Custom Legend
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ReportLegendItem(
                  label: 'Pemasukan',
                  percentage: reportData.incomePercentage,
                  color: colors[0],
                ),
                ReportLegendItem(
                  label: 'Pengeluaran',
                  percentage: reportData.expensePercentage,
                  color: colors[1],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ReportLegendItem extends StatelessWidget {
  final String label;
  final double percentage;
  final Color color;

  const ReportLegendItem({
    super.key,
    required this.label,
    required this.percentage,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            Text(label, style: TextStyle(fontSize: 14, color: Colors.white70)),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          '${percentage.toStringAsFixed(1)}%',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}

// Category Breakdown
class ReportCategoryBreakdown extends StatelessWidget {
  final ReportData reportData;

  const ReportCategoryBreakdown({super.key, required this.reportData});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Breakdown Kategori',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white.withOpacity(0.95),
          ),
        ),
        const SizedBox(height: 16),

        if (reportData.incomeByCategory.isNotEmpty) ...[
          ReportCategoryCard(
            title: 'Pemasukan',
            categories: reportData.incomeByCategory,
            color: _pastelGreen,
            total: reportData.totalIncome,
          ),
          const SizedBox(height: 12),
        ],

        if (reportData.expenseByCategory.isNotEmpty) ...[
          ReportCategoryCard(
            title: 'Pengeluaran',
            categories: reportData.expenseByCategory,
            color: _pastelCoral,
            total: reportData.totalExpense,
          ),
        ],

        if (reportData.incomeByCategory.isEmpty &&
            reportData.expenseByCategory.isEmpty) ...[
          Card(
            elevation: 0,
            color: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: _cardSurface.withOpacity(0.78),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _mutedBorder.withOpacity(0.05)),
              ),
              child: Center(
                child: Text(
                  'Tidak ada data untuk periode ini',
                  style: TextStyle(color: Colors.white70),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class ReportCategoryCard extends StatelessWidget {
  final String title;
  final Map<String, double> categories;
  final Color color;
  final double total;

  const ReportCategoryCard({
    super.key,
    required this.title,
    required this.categories,
    required this.color,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _cardSurface.withOpacity(0.78),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _mutedBorder.withOpacity(0.05)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  title == 'Pemasukan'
                      ? Icons.trending_up
                      : Icons.trending_down,
                  color: color,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            ...categories.entries.map((entry) {
              final percentage = total > 0 ? (entry.value / total * 100) : 0.0;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        entry.key,
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                    Text(
                      'Rp ${CurrencyFormatter.format(entry.value)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '${percentage.toStringAsFixed(1)}%',
                        style: TextStyle(
                          fontSize: 10,
                          color: color,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

// Transactions List
class ReportTransactionsList extends StatelessWidget {
  final ReportData reportData;

  const ReportTransactionsList({super.key, required this.reportData});

  @override
  Widget build(BuildContext context) {
    if (reportData.transactions.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Transaksi Terbaru',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white.withOpacity(0.95),
              ),
            ),
            Text(
              '${reportData.transactions.length} transaksi',
              style: TextStyle(fontSize: 14, color: Colors.white70),
            ),
          ],
        ),
        const SizedBox(height: 16),

        Card(
          elevation: 0,
          color: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Container(
            decoration: BoxDecoration(
              color: _cardSurface.withOpacity(0.78),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _mutedBorder.withOpacity(0.05)),
            ),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount:
                  reportData.transactions.length > 10
                      ? 10
                      : reportData.transactions.length,
              separatorBuilder:
                  (context, index) => Divider(height: 1, color: Colors.white12),
              itemBuilder: (context, index) {
                final tx = reportData.transactions[index];
                return ListTile(
                  dense: true,
                  leading: CircleAvatar(
                    backgroundColor:
                        tx.isIncome
                            ? _pastelGreen.withOpacity(0.12)
                            : _pastelCoral.withOpacity(0.12),
                    child: Icon(
                      tx.isIncome ? Icons.trending_up : Icons.trending_down,
                      color: tx.isIncome ? _pastelGreen : _pastelCoral,
                    ),
                  ),
                  title: Text(
                    tx.category,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (tx.note != null && tx.note!.isNotEmpty)
                        Text(tx.note!, style: TextStyle(color: Colors.white70)),
                      Text(
                        DateFormatter.formatDateTime(tx.date),
                        style: TextStyle(fontSize: 12, color: Colors.white54),
                      ),
                    ],
                  ),
                  trailing: Text(
                    '${tx.isIncome ? '+' : '-'}Rp ${CurrencyFormatter.format(tx.amount)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: tx.isIncome ? _pastelGreen : _pastelCoral,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

// Filter Dialog
class ReportFilterDialog extends StatefulWidget {
  const ReportFilterDialog({super.key});

  @override
  State<ReportFilterDialog> createState() => _ReportFilterDialogState();
}

class _ReportFilterDialogState extends State<ReportFilterDialog> {
  late ReportProvider reportProvider;
  late ReportFilter currentFilter;

  @override
  void initState() {
    super.initState();
    reportProvider = Provider.of<ReportProvider>(context, listen: false);
    currentFilter = reportProvider.currentFilter;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: _cardSurface.withOpacity(0.95),
      titleTextStyle: const TextStyle(
        color: Colors.white,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
      contentTextStyle: const TextStyle(color: Colors.white70),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      title: const Text('Filter Laporan'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Period Selection
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Periode:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 8),

            Wrap(
              spacing: 8,
              children:
                  FilterPeriod.values.map((period) {
                    final isSelected = currentFilter.period == period;
                    return FilterChip(
                      label: Text(
                        reportProvider.getPeriodLabel(period),
                        style: TextStyle(
                          color: isSelected ? Colors.black : Colors.black45,
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: _pastelGreen,
                      backgroundColor: Colors.white12,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            currentFilter = currentFilter.copyWith(
                              period: period,
                            );
                          });
                        }
                      },
                    );
                  }).toList(),
            ),
            const SizedBox(height: 16),

            // Date Selection
            if (currentFilter.period != FilterPeriod.custom) ...[
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  '${reportProvider.getPeriodLabel(currentFilter.period)} Selection',
                  style: const TextStyle(color: Colors.white),
                ),
                subtitle: Text(
                  reportProvider.getPeriodTitle(),
                  style: const TextStyle(color: Colors.white70),
                ),
                trailing: const Icon(
                  Icons.calendar_today,
                  color: Colors.white70,
                ),
                onTap: () async {
                  await _selectDate();
                },
              ),
            ],

            // Custom date range
            if (currentFilter.period == FilterPeriod.custom) ...[
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Tanggal Mulai',
                  style: TextStyle(color: Colors.white),
                ),
                subtitle: Text(
                  currentFilter.startDate != null
                      ? DateFormatter.formatDate(currentFilter.startDate!)
                      : 'Pilih tanggal mulai',
                  style: const TextStyle(color: Colors.white70),
                ),
                trailing: const Icon(
                  Icons.calendar_today,
                  color: Colors.white70,
                ),
                onTap: () async {
                  await _selectStartDate();
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Tanggal Akhir',
                  style: TextStyle(color: Colors.white),
                ),
                subtitle: Text(
                  currentFilter.endDate != null
                      ? DateFormatter.formatDate(currentFilter.endDate!)
                      : 'Pilih tanggal akhir',
                  style: const TextStyle(color: Colors.white70),
                ),
                trailing: const Icon(
                  Icons.calendar_today,
                  color: Colors.white70,
                ),
                onTap: () async {
                  await _selectEndDate();
                },
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal', style: TextStyle(color: Colors.white70)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: _pastelGreen,
            foregroundColor: Colors.black,
          ),
          onPressed: () {
            if (currentFilter.period == FilterPeriod.custom &&
                (currentFilter.startDate == null ||
                    currentFilter.endDate == null)) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Pilih tanggal mulai dan akhir untuk custom range',
                  ),
                ),
              );
              return;
            }
            reportProvider.updateFilter(currentFilter);
            Navigator.pop(context);
          },
          child: const Text('Terapkan'),
        ),
      ],
    );
  }

  Future<void> _selectDate() async {
    if (currentFilter.period == FilterPeriod.yearly) {
      final year = await showDialog<int>(
        context: context,
        builder:
            (context) =>
                YearPickerDialog(initialYear: currentFilter.selectedDate.year),
      );
      if (year != null) {
        setState(() {
          currentFilter = currentFilter.copyWith(selectedDate: DateTime(year));
        });
      }
    } else {
      final date = await showDatePicker(
        context: context,
        initialDate: currentFilter.selectedDate,
        firstDate: DateTime.now().subtract(const Duration(days: 365 * 5)),
        lastDate: DateTime.now(),
        builder: (context, child) {
          // apply dark theme to date picker
          return Theme(
            data: ThemeData.dark().copyWith(
              dialogBackgroundColor: _cardSurface,
            ),
            child: child!,
          );
        },
      );
      if (date != null) {
        setState(() {
          currentFilter = currentFilter.copyWith(selectedDate: date);
        });
      }
    }
  }

  Future<void> _selectStartDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate:
          currentFilter.startDate ??
          DateTime.now().subtract(const Duration(days: 30)),
      firstDate: DateTime.now().subtract(const Duration(days: 365 * 5)),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(dialogBackgroundColor: _cardSurface),
          child: child!,
        );
      },
    );
    if (date != null) {
      setState(() {
        currentFilter = currentFilter.copyWith(startDate: date);
      });
    }
  }

  Future<void> _selectEndDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: currentFilter.endDate ?? DateTime.now(),
      firstDate:
          currentFilter.startDate ??
          DateTime.now().subtract(const Duration(days: 365 * 5)),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(dialogBackgroundColor: _cardSurface),
          child: child!,
        );
      },
    );
    if (date != null) {
      setState(() {
        currentFilter = currentFilter.copyWith(endDate: date);
      });
    }
  }
}

// Year Picker Dialog
class YearPickerDialog extends StatefulWidget {
  final int initialYear;

  const YearPickerDialog({super.key, required this.initialYear});

  @override
  State<YearPickerDialog> createState() => _YearPickerDialogState();
}

class _YearPickerDialogState extends State<YearPickerDialog> {
  late int selectedYear;

  @override
  void initState() {
    super.initState();
    selectedYear = widget.initialYear;
  }

  @override
  Widget build(BuildContext context) {
    final currentYear = DateTime.now().year;
    final years = List.generate(10, (index) => currentYear - index);

    return AlertDialog(
      backgroundColor: _cardSurface.withOpacity(0.95),
      title: const Text('Pilih Tahun', style: TextStyle(color: Colors.white)),
      content: SizedBox(
        width: double.maxFinite,
        height: 300,
        child: ListView.builder(
          itemCount: years.length,
          itemBuilder: (context, index) {
            final year = years[index];
            final isSelected = year == selectedYear;

            return ListTile(
              title: Text(
                year.toString(),
                style: TextStyle(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? _pastelGreen : Colors.white70,
                ),
              ),
              selected: isSelected,
              onTap: () {
                setState(() {
                  selectedYear = year;
                });
              },
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal', style: TextStyle(color: Colors.white70)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: _pastelGreen,
            foregroundColor: Colors.black,
          ),
          onPressed: () => Navigator.pop(context, selectedYear),
          child: const Text('Pilih'),
        ),
      ],
    );
  }
}
