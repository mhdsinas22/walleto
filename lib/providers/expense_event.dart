part of 'expense_provider.dart';

sealed class ExpenseEvent extends Equatable {
  const ExpenseEvent();

  @override
  List<Object?> get props => [];
}

class ExpenseObserveRequested extends ExpenseEvent {
  const ExpenseObserveRequested(this.uid);

  final String uid;

  @override
  List<Object?> get props => [uid];
}

class ExpenseMonthChanged extends ExpenseEvent {
  const ExpenseMonthChanged(this.month);

  final DateTime month;

  @override
  List<Object?> get props => [month];
}

class ExpenseCategoryChanged extends ExpenseEvent {
  const ExpenseCategoryChanged(this.category);

  final String? category;

  @override
  List<Object?> get props => [category];
}

class ExpenseAddRequested extends ExpenseEvent {
  const ExpenseAddRequested(this.expense);

  final Expense expense;

  @override
  List<Object?> get props => [expense];
}

class ExpenseUpdateRequested extends ExpenseEvent {
  const ExpenseUpdateRequested(this.expense);

  final Expense expense;

  @override
  List<Object?> get props => [expense];
}

class ExpenseDeleteRequested extends ExpenseEvent {
  const ExpenseDeleteRequested(this.expenseId);

  final String expenseId;

  @override
  List<Object?> get props => [expenseId];
}

class _ExpensesSynced extends ExpenseEvent {
  const _ExpensesSynced(this.expenses);

  final List<Expense> expenses;

  @override
  List<Object?> get props => [expenses];
}
