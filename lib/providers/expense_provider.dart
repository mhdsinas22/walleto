import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:walleto/models/expense.dart';
import 'package:walleto/services/firestore_service.dart';

part 'expense_event.dart';
part 'expense_state.dart';

/// Syncs Firestore expenses, filters, and CRUD requests through a single Bloc.
class ExpenseBloc extends Bloc<ExpenseEvent, ExpenseState> {
  ExpenseBloc({FirestoreService? firestoreService})
    : _firestoreService = firestoreService ?? FirestoreService(),
      super(ExpenseState.initial()) {
    on<ExpenseObserveRequested>(_onObserveRequested);
    on<ExpenseMonthChanged>(_onMonthChanged);
    on<ExpenseCategoryChanged>(_onCategoryChanged);
    on<ExpenseAddRequested>(_onAddRequested);
    on<ExpenseUpdateRequested>(_onUpdateRequested);
    on<ExpenseDeleteRequested>(_onDeleteRequested);
    on<_ExpensesSynced>(_onExpensesSynced);
  }

  final FirestoreService _firestoreService;
  StreamSubscription<List<Expense>>? _expensesSubscription;
  String? _uid;

  void _onObserveRequested(
    ExpenseObserveRequested event,
    Emitter<ExpenseState> emit,
  ) {
    _uid = event.uid;
    emit(state.copyWith(status: ExpenseStatus.loading));
    _listenForMonth(state.selectedMonth, emit);
  }

  void _onMonthChanged(ExpenseMonthChanged event, Emitter<ExpenseState> emit) {
    emit(
      state.copyWith(selectedMonth: event.month, status: ExpenseStatus.loading),
    );
    _listenForMonth(event.month, emit);
  }

  void _onCategoryChanged(
    ExpenseCategoryChanged event,
    Emitter<ExpenseState> emit,
  ) {
    emit(
      state.copyWith(
        categoryFilter: event.category,
        clearCategory: event.category == null,
      ),
    );
  }

  Future<void> _onAddRequested(
    ExpenseAddRequested event,
    Emitter<ExpenseState> emit,
  ) async {
    if (_uid == null) return;
    await _firestoreService.createExpense(_uid!, event.expense);
  }

  Future<void> _onUpdateRequested(
    ExpenseUpdateRequested event,
    Emitter<ExpenseState> emit,
  ) async {
    if (_uid == null) return;
    await _firestoreService.updateExpense(_uid!, event.expense);
  }

  Future<void> _onDeleteRequested(
    ExpenseDeleteRequested event,
    Emitter<ExpenseState> emit,
  ) async {
    if (_uid == null) return;
    await _firestoreService.deleteExpense(_uid!, event.expenseId);
  }

  Future<void> _onExpensesSynced(
    _ExpensesSynced event,
    Emitter<ExpenseState> emit,
  ) async {
    emit(
      state.copyWith(expenses: event.expenses, status: ExpenseStatus.success),
    );
    await _refreshMonthlyTotal(emit);
  }

  void _listenForMonth(DateTime month, Emitter<ExpenseState> emit) {
    if (_uid == null) return;
    _expensesSubscription?.cancel();
    _expensesSubscription = _firestoreService
        .listenMonthlyExpenses(uid: _uid!, month: month)
        .listen((expenses) => add(_ExpensesSynced(expenses)));
    _refreshMonthlyTotal(emit);
  }

  Future<void> _refreshMonthlyTotal(Emitter<ExpenseState> emit) async {
    if (_uid == null) return;
    final total = await _firestoreService.sumMonthlyExpenses(
      uid: _uid!,
      month: state.selectedMonth,
    );
    emit(state.copyWith(total: total));
  }

  @override
  Future<void> close() {
    _expensesSubscription?.cancel();
    return super.close();
  }
}
