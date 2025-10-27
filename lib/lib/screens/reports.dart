import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/transaction.dart';
import 'home.dart';
import 'budget_planner.dart';
import 'charts.dart';
import 'profile.dart';

class ReportsScreen extends StatefulWidget {
  final List<Transaction> transactions;
  const ReportsScreen({super.key, required this.transactions});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> with SingleTickerProviderStateMixin {
  final int _selectedIndex = 3; // Reports tab is selected by default
  late AnimationController _controller;

  double get _monthlyIncome => widget.transactions
      .where((t) => !t.isExpense && t.date.month == DateTime.now().month)
      .fold(0.0, (sum, t) => sum + t.amount);
  double get _monthlyExpense => widget.transactions
      .where((t) => t.isExpense && t.date.month == DateTime.now().month)
      .fold(0.0, (sum, t) => sum + t.amount);
  double get _monthlyBalance => _monthlyIncome - _monthlyExpense;

  Map<String, double> _getCategoryExpenses() {
    Map<String, double> data = {};
    for (var t in widget.transactions.where((t) => t.isExpense && t.date.month == DateTime.now().month)) {
      data[t.category] = (data[t.category] ?? 0.0) + t.amount;
    }
    return data;
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onNavItemTapped(int index) {
    if (index != _selectedIndex) {
      Widget nextScreen;
      switch (index) {
        case 0: // Home
          nextScreen = const HomeScreen();
          break;
        case 1: // Budget Planner
          nextScreen = const BudgetPlannerScreen();
          break;
        case 2: // Charts
          nextScreen = ChartsScreen(transactions: widget.transactions);
          break;
        case 3: // Reports (current screen)
          return; // No navigation needed
        case 4: // Profile
          nextScreen = const ProfileScreen();
          break;
        default:
          return;
      }
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => nextScreen),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoryData = _getCategoryExpenses();
    List<PieChartSectionData> sections = categoryData.entries.map((e) {
      return PieChartSectionData(
        value: e.value,
        title: '\$${e.value.toStringAsFixed(2)}',
        color: Colors.primaries[categoryData.keys.toList().indexOf(e.key) % Colors.primaries.length],
        titleStyle: const TextStyle(fontSize: 12, color: Colors.white, fontFamily: 'Poppins'),
        radius: 80,
      );
    }).toList();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blueAccent, Colors.purpleAccent],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header with circular logo
              Container(
                padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: Colors.white.withValues(alpha: 0.2),
                      child: ClipOval(
                        child: Image.asset(
                          'assets/images/logo.png',
                          width: 40,
                          height: 40,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Financial Reports',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ],
                ),
              ),
              // Reports Dashboard
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Monthly Overview',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          fontFamily: 'Poppins',
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Divider(color: Colors.white54, thickness: 1),
                      const SizedBox(height: 8),
                      Card(
                        elevation: 8,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.greenAccent.withValues(alpha: 0.1),
                            child: const Icon(Icons.arrow_upward, color: Colors.greenAccent),
                          ),
                          title: const Text(
                            'Monthly Income',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'Poppins'),
                          ),
                          subtitle: Text(
                            NumberFormat.currency(symbol: '\$').format(_monthlyIncome),
                            style: const TextStyle(fontSize: 16, color: Colors.grey, fontFamily: 'Poppins'),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Card(
                        elevation: 8,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.redAccent.withValues(alpha: 0.1),
                            child: const Icon(Icons.arrow_downward, color: Colors.redAccent),
                          ),
                          title: const Text(
                            'Monthly Expense',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'Poppins'),
                          ),
                          subtitle: Text(
                            NumberFormat.currency(symbol: '\$').format(_monthlyExpense),
                            style: const TextStyle(fontSize: 16, color: Colors.grey, fontFamily: 'Poppins'),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Card(
                        elevation: 8,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.blueAccent.withValues(alpha: 0.1),
                            child: const Icon(Icons.account_balance, color: Colors.blueAccent),
                          ),
                          title: const Text(
                            'Monthly Balance',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'Poppins'),
                          ),
                          subtitle: Text(
                            NumberFormat.currency(symbol: '\$').format(_monthlyBalance),
                            style: TextStyle(
                              fontSize: 16,
                              color: _monthlyBalance >= 0 ? Colors.green : Colors.redAccent,
                              fontFamily: 'Poppins',
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Card(
                        elevation: 8,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Spending Breakdown',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'Poppins'),
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                height: 200,
                                child: PieChart(
                                  PieChartData(
                                    sections: sections.isEmpty
                                        ? [PieChartSectionData(value: 1, title: 'No Data', color: Colors.grey, radius: 80)]
                                        : sections,
                                    sectionsSpace: 2,
                                    centerSpaceRadius: 40,
                                    pieTouchData: PieTouchData(),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                children: categoryData.entries.map((e) {
                                  int index = categoryData.keys.toList().indexOf(e.key);
                                  return Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 12,
                                        height: 12,
                                        color: Colors.primaries[index % Colors.primaries.length],
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${e.key}: \$${e.value.toStringAsFixed(2)}',
                                        style: TextStyle(fontSize: 14, color: Colors.grey[800], fontFamily: 'Poppins'),
                                      ),
                                    ],
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onNavItemTapped,
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor: Colors.white70,
        backgroundColor: Colors.black.withValues(alpha: 0.8),
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Poppins'),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.normal, fontFamily: 'Poppins'),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet),
            label: 'Budget',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: 'Charts',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assessment),
            label: 'Reports',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}