import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../models/transaction.dart';
// import 'home.dart';
// import 'budget_planner.dart';
// import 'reports.dart';
// import 'profile.dart';

class ChartsScreen extends StatefulWidget {
  final List<Transaction> transactions;
  const ChartsScreen({super.key, required this.transactions});

  @override
  State<ChartsScreen> createState() => _ChartsScreenState();
}

class _ChartsScreenState extends State<ChartsScreen> with SingleTickerProviderStateMixin {
  // final int _selectedIndex = 2; // Charts tab is selected by default
  late AnimationController _controller;

  Map<String, double> _getCategoryExpenses() {
    Map<String, double> data = {};
    for (var t in widget.transactions.where((t) => t.isExpense)) {
      data[t.category] = (data[t.category] ?? 0) + t.amount;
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

  @override
  Widget build(BuildContext context) {
    final categoryData = _getCategoryExpenses();
    List<PieChartSectionData> sections = categoryData.entries.map((e) {
      return PieChartSectionData(
        value: e.value,
        title: '\$${e.value.toStringAsFixed(2)}',
        color: Colors.primaries[categoryData.keys.toList().indexOf(e.key) % Colors.primaries.length],
        titleStyle: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold, fontFamily: 'Poppins'),
        radius: 100,
        borderSide: const BorderSide(color: Colors.white, width: 2),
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
                      'Spending Charts',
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
              // Chart and Legend
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Card(
                        elevation: 8,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            children: [
                              const Text(
                                'Expense Distribution',
                                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, fontFamily: 'Poppins'),
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                height: 300,
                                child: PieChart(
                                  PieChartData(
                                    sections: sections.isEmpty
                                        ? [PieChartSectionData(value: 1, title: 'No Data', color: Colors.grey, radius: 100, borderSide: const BorderSide(color: Colors.white, width: 2))]
                                        : sections,
                                    sectionsSpace: 2,
                                    centerSpaceRadius: 40,
                                    pieTouchData: PieTouchData(
                                      touchCallback: (FlTouchEvent event, pieTouchResponse) {
                                        if (!event.isInterestedForInteractions || pieTouchResponse == null || pieTouchResponse.touchedSection == null) return;
                                        // Handle tap if needed (e.g., show details)
                                      },
                                    ),
                                  ),
                                ),
                              ),
                            ],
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
                                'Legend',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'Poppins'),
                              ),
                              const SizedBox(height: 8),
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
                                        style: TextStyle(fontSize: 14, color: Colors.grey.shade800, fontFamily: 'Poppins'),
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
    );
  }
}