import 'package:fintrackapp/data/local/db.dart';
import 'package:fintrackapp/providers/auth_providers.dart';
import 'package:fintrackapp/providers/transaction_providers.dart';
import 'package:fintrackapp/providers/user_provider.dart';
import 'package:fintrackapp/ui/screens/add_transaction.dart';
import 'package:fintrackapp/ui/screens/controlling_budget.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'home_screen.dart';
import 'report_screen.dart';

class BottomNavScreen extends StatefulWidget {
  const BottomNavScreen({super.key});

  @override
  State<BottomNavScreen> createState() => _BottomNavScreenState();
}

class _BottomNavScreenState extends State<BottomNavScreen> {
  int _selectedIndex = 0;

  final PageController _pageController = PageController();

  void _onItemTapped(int index) {
    _pageController.jumpToPage(index);
    setState(() => _selectedIndex = index);
  }

  final List<Widget> _screens = const [
    HomeScreen(),
    AddTransactionScreen(),
    ReportScreen(),
    SavingsTargetScreen(),
  ];
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    Future.microtask(() async {
      Provider.of<UserProvider>(context, listen: false).loadUserProfile();

      final auth = Provider.of<AuthProvider>(context, listen: false);
      final txProvider = Provider.of<TransactionProvider>(
        context,
        listen: false,
      );

      if (auth.localUserId != null) {
        await LocalDB.debugPrintAllsavings();
        await LocalDB.getAll();
        await txProvider.loadLocalTransactions();
        await txProvider.syncTransactions();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (_selectedIndex != 0) {
          // Jika bukan di tab Home, balikkan ke Home
          _onItemTapped(0);
          return false; // cegah keluar
        }
        return true; // sudah di Home, boleh keluar
      },
      child: Scaffold(
        extendBody: true,
        body: PageView(
          controller: _pageController,
          onPageChanged: (index) {
            setState(() => _selectedIndex = index);
          },
          children: _screens,
        ),
        bottomNavigationBar: BottomNavigationBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: Colors.blue,
          unselectedItemColor: Colors.grey,

          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
            BottomNavigationBarItem(
              icon: Icon(Icons.add_circle_outline),
              label: "Tambah",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.pie_chart),
              label: "Laporan",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.account_balance_wallet),
              label: "Budget",
            ),
          ],
        ),
      ),
    );
  }
}
