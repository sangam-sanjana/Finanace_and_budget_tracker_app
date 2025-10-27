import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:carousel_slider/carousel_slider.dart';
import '../models/transaction.dart';
import 'add_transaction.dart';
import 'expense_list.dart';
import 'charts.dart';
import 'budget_planner.dart';
import 'reports.dart';
import 'profile.dart';
import 'settings.dart';
import 'login.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  // Non-final due to state updates via setState
  // ignore: prefer_final_fields
  List<Transaction> _transactions = [
    Transaction(id: '1', title: 'Salary', amount: 5000, date: DateTime.now(), isExpense: false, category: 'Income'),
    Transaction(id: '2', title: 'Groceries', amount: 200, date: DateTime.now().subtract(const Duration(days: 1)), isExpense: true, category: 'Food'),
    Transaction(id: '3', title: 'Rent', amount: 1500, date: DateTime.now().subtract(const Duration(days: 2)), isExpense: true, category: 'Housing'),
  ];

  int _selectedIndex = 0; // Tracks the selected bottom navigation item

  double get _totalIncome => _transactions.where((t) => !t.isExpense).fold(0, (sum, t) => sum + t.amount);
  double get _totalExpense => _transactions.where((t) => t.isExpense).fold(0, (sum, t) => sum + t.amount);
  double get _balance => _totalIncome - _totalExpense;

  void _addTransaction(Transaction transaction) {
    setState(() {
      _transactions.add(transaction);
    });
  }

  void _logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', false);
    if (mounted) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginScreen()));
    }
  }

  void _onNavItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Widget _getSelectedScreen() {
    switch (_selectedIndex) {
      case 0: // Home
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Carousel Slider
              CarouselSlider(
                options: CarouselOptions(
                  height: 180.0, // Increased height for better visibility
                  autoPlay: true,
                  autoPlayInterval: const Duration(seconds: 3),
                  enlargeCenterPage: true,
                  aspectRatio: 16 / 9,
                  viewportFraction: 0.9, // Wider carousel
                ),
                items: [
                  _buildCarouselItem(
                    'Track Your Spending!',
                    'Stay on top of your expenses.',
                    'assets/images/banner1.jpg',
                    Colors.blue.shade100,
                  ),
                  _buildCarouselItem(
                    'Set Budget Goals',
                    'Plan your finances effectively.',
                    'assets/images/banner2.jpg',
                    Colors.green.shade100,
                  ),
                  _buildCarouselItem(
                    'View Detailed Reports',
                    'Analyze your financial trends.',
                    'assets/images/banner3.jpg',
                    Colors.purple.shade100,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildSummaryCard(
                'Balance',
                _balance,
                Icons.account_balance,
                Colors.greenAccent,
                () => Navigator.push(context, MaterialPageRoute(builder: (context) => ReportsScreen(transactions: _transactions))),
              ),
              const SizedBox(height: 16),
              _buildSummaryCard(
                'Income',
                _totalIncome,
                Icons.arrow_upward,
                Colors.blueAccent,
                () => Navigator.push(context, MaterialPageRoute(builder: (context) => ExpenseListScreen(transactions: _transactions))),
              ),
              const SizedBox(height: 16),
              _buildSummaryCard(
                'Expense',
                _totalExpense,
                Icons.arrow_downward,
                Colors.redAccent,
                () => Navigator.push(context, MaterialPageRoute(builder: (context) => ExpenseListScreen(transactions: _transactions))),
              ),
            ],
          ),
        );
      case 1: // Budget Planner
        return const BudgetPlannerScreen();
      case 2: // Charts
        return ChartsScreen(transactions: _transactions);
      case 3: // Settings
        return const SettingsScreen();
      case 4: // Profile
        return const ProfileScreen();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildCarouselItem(String title, String subtitle, String imagePath, Color backgroundColor) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Background image
            Image.asset(
              imagePath,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                color: backgroundColor,
                child: const Center(
                  child: Icon(Icons.image_not_supported, size: 50, color: Colors.white70),
                ),
              ),
            ),
            // Gradient overlay for better text readability
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.black.withOpacity(0.5), Colors.transparent],
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                ),
              ),
            ),
            // Text content
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          blurRadius: 4.0,
                          color: Colors.black54,
                          offset: Offset(1.0, 1.0),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.white70,
                      shadows: [
                        Shadow(
                          blurRadius: 4.0,
                          color: Colors.black54,
                          offset: Offset(1.0, 1.0),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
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
                      backgroundColor: Colors.white.withOpacity(0.2),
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
                      'Finance & Budget Tracker',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              // Main content
              Expanded(
                child: _getSelectedScreen(),
              ),
            ],
          ),
        ),
      ),
      drawer: Drawer(
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blueAccent, Colors.purpleAccent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: ListView(
            children: [
              DrawerHeader(
                decoration: const BoxDecoration(color: Colors.transparent),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: Colors.white.withOpacity(0.2),
                      child: ClipOval(
                        child: Image.asset(
                          'assets/images/logo.png',
                          width: 70,
                          height: 70,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Menu',
                      style: TextStyle(fontSize: 24, color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              _buildDrawerItem('Home', Icons.home, () => Navigator.pop(context)),
              _buildDrawerItem('Add Transaction', Icons.add_circle, () => Navigator.push(context, MaterialPageRoute(builder: (context) => AddTransactionScreen(onAdd: _addTransaction)))),
              _buildDrawerItem('Expense List', Icons.list, () => Navigator.push(context, MaterialPageRoute(builder: (context) => ExpenseListScreen(transactions: _transactions)))),
              _buildDrawerItem('Reports', Icons.assessment, () => Navigator.push(context, MaterialPageRoute(builder: (context) => ReportsScreen(transactions: _transactions)))),
              _buildDrawerItem('Logout', Icons.logout, _logout),
            ],
          ),
        ),
      ),
      floatingActionButton: _selectedIndex == 0 // Show FAB only on Home tab
          ? FloatingActionButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => AddTransactionScreen(onAdd: _addTransaction))),
              backgroundColor: Colors.blueAccent,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onNavItemTapped,
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor: Colors.white70,
        backgroundColor: Colors.black.withOpacity(0.8),
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.normal),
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
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String title, double amount, IconData icon, Color color, VoidCallback onTap) {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: color.withOpacity(0.1),
            child: Icon(icon, color: color),
          ),
          title: Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          subtitle: Text(
            NumberFormat.currency(symbol: '\$').format(amount),
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
        ),
      ),
    );
  }

  Widget _buildDrawerItem(String title, IconData icon, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.white),
      title: Text(
        title,
        style: const TextStyle(color: Colors.white, fontSize: 16),
      ),
      onTap: onTap,
    );
  }
}