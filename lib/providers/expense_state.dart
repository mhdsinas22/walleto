part of 'expense_provider.dart';

enum ExpenseStatus { initial, loading, success, failure }

class ExpenseState extends Equatable {
  const ExpenseState({
    required this.expenses,
    required this.total,
    required this.selectedMonth,
    this.categoryFilter,
    required this.status,
    this.errorMessage,
  });

  factory ExpenseState.initial() => ExpenseState(
    expenses: const [],
    total: 0,
    selectedMonth: DateTime.now(),
    status: ExpenseStatus.initial,
  );

  final List<Expense> expenses;
  final double total;
  final DateTime selectedMonth;
  final String? categoryFilter;
  final ExpenseStatus status;
  final String? errorMessage;

  List<Expense> get filteredExpenses {
    if (categoryFilter == null) return expenses;
    return expenses
        .where((expense) => expense.category == categoryFilter)
        .toList();
  }

  ExpenseState copyWith({
    List<Expense>? expenses,
    double? total,
    DateTime? selectedMonth,
    String? categoryFilter,
    ExpenseStatus? status,
    String? errorMessage,
    bool clearCategory = false,
    bool clearError = false,
  }) {
    return ExpenseState(
      expenses: expenses ?? this.expenses,
      total: total ?? this.total,
      selectedMonth: selectedMonth ?? this.selectedMonth,
      categoryFilter:
          clearCategory ? null : (categoryFilter ?? this.categoryFilter),
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    expenses,
    total,
    selectedMonth,
    categoryFilter,
    status,
    errorMessage,
  ];
}
