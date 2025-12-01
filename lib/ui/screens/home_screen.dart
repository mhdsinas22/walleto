import 'package:flutter/material.dart';
import 'package:walleto/main.dart';
import 'package:walleto/models/expense.dart';
import 'package:walleto/models/income.dart';
import 'package:walleto/services/auth_service.dart';
import 'package:walleto/ui/screens/add_expense_screen.dart';
import 'package:walleto/ui/screens/add_income_screen.dart';
import 'package:walleto/ui/screens/login_screen.dart';
import 'package:walleto/ui/widgets/category_filter.dart';
import 'package:walleto/ui/widgets/empty_placeholder.dart';
import 'package:walleto/ui/widgets/expense_list_tile.dart';
import 'package:walleto/ui/widgets/income_list_tile.dart';
import 'package:walleto/ui/widgets/month_selector.dart';
import 'package:walleto/ui/widgets/summary_card.dart';
import 'package:walleto/utils/constants.dart';
import 'package:walleto/utils/date_utils.dart';
import 'package:walleto/utils/navigator.dart';

/// Dashboard that surfaces totals, filters, and income/expense lists.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const routeName = '/home';

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final _authService = AuthService();
  late final TabController _tabController;

  DateTime _selectedMonth = DateTime.now();
  String? _expenseCategoryFilter;
  String? _incomeCategoryFilter;
  final List<Expense> _expenses = [];
  final List<Income> _incomes = [];
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this)
      ..addListener(() => setState(() {}));
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final expenses = await _fetchExpensesForMonth(_selectedMonth);
      final incomes = await _fetchIncomesForMonth(_selectedMonth);

      if (!mounted) return;

      setState(() {
        _expenses
          ..clear()
          ..addAll(expenses);
        _incomes
          ..clear()
          ..addAll(incomes);
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<List<Expense>> _fetchExpensesForMonth(DateTime month) async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('User not logged in');
    }
    final start = AppDateUtils.startOfMonth(month).toIso8601String();
    final end = AppDateUtils.endOfMonth(month).toIso8601String();
    final response = await supabase
        .from('expenses')
        .select()
        .eq('user_id', userId)
        .gte('date', start)
        .lte('date', end)
        .order('date', ascending: false);
    return (response as List<dynamic>)
        .map((item) => Expense.fromMap(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<Income>> _fetchIncomesForMonth(DateTime month) async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('User not logged in');
    }
    final start = AppDateUtils.startOfMonth(month).toIso8601String();
    final end = AppDateUtils.endOfMonth(month).toIso8601String();
    final response = await supabase
        .from('incomes')
        .select()
        .eq('user_id', userId)
        .gte('date', start)
        .lte('date', end)
        .order('date', ascending: false);
    return (response as List<dynamic>)
        .map((item) => Income.fromMap(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> _signOut() async {
    try {
      await _authService.signOut();
      if (mounted) {
        Appnavigotor.pushreplace(context, const LoginScreen());
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error signing out: ${e.toString()}')),
        );
      }
    }
  }

  void _changeMonth(int delta) {
    setState(() {
      _selectedMonth = DateTime(
        _selectedMonth.year,
        _selectedMonth.month + delta,
      );
    });
    _loadData();
  }

  Future<void> _openExpenseForm({Expense? expense}) async {
    final shouldRefresh = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => const AddExpenseScreen(),
        settings: RouteSettings(arguments: expense),
      ),
    );
    if (shouldRefresh == true) {
      await _loadData();
    }
  }

  Future<void> _openIncomeForm() async {
    final shouldRefresh = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => const AddIncomeScreen()));
    if (shouldRefresh == true) {
      await _loadData();
    }
  }

  Future<void> _deleteExpense(String id) async {
    try {
      await supabase.from('expenses').delete().eq('id', id);
      if (!mounted) return;
      setState(() {
        _expenses.removeWhere((expense) => expense.id == id);
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Expense deleted')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to delete expense: $e')));
    }
  }

  Future<void> _deleteIncome(String id) async {
    try {
      await supabase.from('incomes').delete().eq('id', id);
      if (!mounted) return;
      setState(() {
        _incomes.removeWhere((income) => income.id == id);
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Income deleted')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to delete income: $e')));
    }
  }

  List<Expense> get _visibleExpenses {
    if (_expenseCategoryFilter == null) {
      return List.unmodifiable(_expenses);
    }
    return _expenses
        .where((expense) => expense.category == _expenseCategoryFilter)
        .toList();
  }

  List<Income> get _visibleIncomes {
    if (_incomeCategoryFilter == null) {
      return List.unmodifiable(_incomes);
    }
    return _incomes
        .where((income) => income.category == _incomeCategoryFilter)
        .toList();
  }

  double get _monthlyExpenseTotal =>
      _expenses.fold(0.0, (sum, e) => sum + e.amount);

  double get _monthlyIncomeTotal =>
      _incomes.fold(0.0, (sum, income) => sum + income.amount);

  double get _netBalance => _monthlyIncomeTotal - _monthlyExpenseTotal;

  String get _monthLabel => AppDateUtils.formatMonth(_selectedMonth);

  Widget _buildLoadingState() {
    return const Center(child: CircularProgressIndicator());
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(_errorMessage ?? 'Something went wrong'),
          const SizedBox(height: 12),
          FilledButton(onPressed: _loadData, child: const Text('Retry')),
        ],
      ),
    );
  }

  Widget _buildExpenseTab() {
    if (_isLoading) return _buildLoadingState();
    if (_errorMessage != null) return _buildErrorState();

    final expenses = _visibleExpenses;

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SummaryCard(
            title: 'Total spent in $_monthLabel',
            subtitle: 'Net balance: \$${_netBalance.toStringAsFixed(2)}',
            amount: _monthlyExpenseTotal,
          ),
          MonthSelector(
            month: _selectedMonth,
            onPrevious: () => _changeMonth(-1),
            onNext: () => _changeMonth(1),
          ),
          CategoryFilterChips(
            categories: ExpenseCategories.values,
            selectedCategory: _expenseCategoryFilter,
            onChanged: (category) {
              setState(() => _expenseCategoryFilter = category);
            },
          ),
          if (expenses.isEmpty)
            const EmptyPlaceholder(message: 'No expenses yet for this month.'),
          ...expenses.map(
            (expense) => ExpenseListTile(
              expense: expense,
              onTap: () => _openExpenseForm(expense: expense),
              onDelete: () => _deleteExpense(expense.id),
            ),
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildIncomeTab() {
    if (_isLoading) return _buildLoadingState();
    if (_errorMessage != null) return _buildErrorState();

    final incomes = _visibleIncomes;

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SummaryCard(
            title: 'Total earned in $_monthLabel',
            subtitle: 'Net balance: \$${_netBalance.toStringAsFixed(2)}',
            amount: _monthlyIncomeTotal,
          ),
          MonthSelector(
            month: _selectedMonth,
            onPrevious: () => _changeMonth(-1),
            onNext: () => _changeMonth(1),
          ),
          CategoryFilterChips(
            categories: IncomeCategories.values,
            selectedCategory: _incomeCategoryFilter,
            onChanged: (category) {
              setState(() => _incomeCategoryFilter = category);
            },
          ),
          if (incomes.isEmpty)
            const EmptyPlaceholder(
              message: 'No income entries for this month.',
            ),
          ...incomes.map(
            (income) => IncomeListTile(
              income: income,
              onDelete: () => _deleteIncome(income.id),
            ),
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isExpenseTab = _tabController.index == 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Finance Tracker'),
        actions: [
          IconButton(icon: const Icon(Icons.logout), onPressed: _signOut),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.trending_down), text: 'Expenses'),
            Tab(icon: Icon(Icons.trending_up), text: 'Income'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed:
            isExpenseTab ? () => _openExpenseForm() : () => _openIncomeForm(),
        child: Icon(
          isExpenseTab ? Icons.remove_circle_outline : Icons.attach_money,
        ),
      ),
      body: SafeArea(
        child: TabBarView(
          controller: _tabController,
          children: [_buildExpenseTab(), _buildIncomeTab()],
        ),
      ),
    );
  }
}
