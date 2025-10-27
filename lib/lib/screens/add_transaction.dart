import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/transaction.dart';
import 'home.dart';
import 'budget_planner.dart';
import 'charts.dart';
import 'reports.dart';
import 'profile.dart';
// import 'settings.dart';

class AddTransactionScreen extends StatefulWidget {
  final Function(Transaction) onAdd;
  const AddTransactionScreen({super.key, required this.onAdd});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> with SingleTickerProviderStateMixin {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  bool _isExpense = true;
  String _category = 'Food';
  DateTime _selectedDate = DateTime.now();
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  int _selectedIndex = 0; // Default to Home tab, adjusted from -1 to a valid index

  void _submit() {
    if (_titleController.text.isEmpty || _amountController.text.isEmpty) return;
    final transaction = Transaction(
      id: DateTime.now().toString(),
      title: _titleController.text,
      amount: double.parse(_amountController.text),
      date: _selectedDate,
      isExpense: _isExpense,
      category: _category,
    );
    widget.onAdd(transaction);
    Navigator.pop(context); // This handles going back after adding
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
          nextScreen = ChartsScreen(transactions: []);
          break;
        case 3: // Reports
          nextScreen = ReportsScreen(transactions: []);
          break;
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
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
                      backgroundColor: Color.fromRGBO(255, 255, 255, 0.2),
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
                      'Add Transaction',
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
              // Form
              Expanded(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16.0),
                    child: Card(
                      elevation: 8,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Transaction Details',
                              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, fontFamily: 'Poppins'),
                            ),
                            const SizedBox(height: 16),
                            TextField(
                              controller: _titleController,
                              decoration: const InputDecoration(
                                labelText: 'Title',
                                border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
                                labelStyle: TextStyle(fontFamily: 'Poppins'),
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextField(
                              controller: _amountController,
                              decoration: const InputDecoration(
                                labelText: 'Amount',
                                border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
                                labelStyle: TextStyle(fontFamily: 'Poppins'),
                              ),
                              keyboardType: TextInputType.number,
                            ),
                            const SizedBox(height: 16),
                            ListTile(
                              title: const Text('Is Expense?', style: TextStyle(fontFamily: 'Poppins')),
                              trailing: Switch(
                                value: _isExpense,
                                onChanged: (val) => setState(() => _isExpense = val),
                                thumbColor: WidgetStateProperty.resolveWith<Color?>((Set<WidgetState> states) {
                                  if (states.contains(WidgetState.selected)) {
                                    return Colors.blueAccent;
                                  }
                                  return null;
                                }),
                              ),
                            ),
                            const SizedBox(height: 16),
                            DropdownButtonFormField<String>(
                              initialValue: _category,
                              items: ['Food', 'Housing', 'Transport', 'Entertainment', 'Income']
                                  .map((cat) => DropdownMenuItem(value: cat, child: Text(cat, style: const TextStyle(fontFamily: 'Poppins'))))
                                  .toList(),
                              onChanged: (val) => setState(() => _category = val!),
                              decoration: const InputDecoration(
                                labelText: 'Category',
                                border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
                                labelStyle: TextStyle(fontFamily: 'Poppins'),
                              ),
                            ),
                            const SizedBox(height: 16),
                            ListTile(
                              title: Text(
                                'Date: ${DateFormat.yMMMd().format(_selectedDate)}',
                                style: const TextStyle(fontFamily: 'Poppins'),
                              ),
                              trailing: const Icon(Icons.calendar_today, color: Colors.blueAccent),
                              onTap: () async {
                                DateTime? picked = await showDatePicker(
                                  context: context,
                                  initialDate: _selectedDate,
                                  firstDate: DateTime(2000),
                                  lastDate: DateTime(2100),
                                );
                                if (picked != null) setState(() => _selectedDate = picked);
                              },
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              tileColor: Colors.grey[200],
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _submit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blueAccent,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                              child: const Text(
                                'Add Transaction',
                                style: TextStyle(fontSize: 16, fontFamily: 'Poppins',color: Colors.white,),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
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