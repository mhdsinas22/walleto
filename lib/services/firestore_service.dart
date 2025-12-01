import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:walleto/models/expense.dart';
import 'package:walleto/utils/date_utils.dart';

/// Handles all Firestore reads/writes for the nested expense collection.
class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _expensesRef(String uid) {
    return _firestore.collection('users').doc(uid).collection('expenses');
  }

  Future<void> createExpense(String uid, Expense expense) async {
    await _expensesRef(uid).add(expense.toMap());
  }

  Future<void> updateExpense(String uid, Expense expense) async {
    await _expensesRef(uid).doc(expense.id).update(expense.toMap());
  }

  Future<void> deleteExpense(String uid, String expenseId) async {
    await _expensesRef(uid).doc(expenseId).delete();
  }

  Stream<List<Expense>> listenMonthlyExpenses({
    required String uid,
    required DateTime month,
  }) {
    final start = AppDateUtils.startOfMonth(month);
    final end = AppDateUtils.endOfMonth(month);

    return _expensesRef(uid)
        .orderBy('date', descending: true)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('date', isLessThanOrEqualTo: Timestamp.fromDate(end))
        .snapshots()
        .map((snapshot) => snapshot.docs.map(Expense.fromDoc).toList());
  }

  Future<double> sumMonthlyExpenses({
    required String uid,
    required DateTime month,
  }) async {
    final start = AppDateUtils.startOfMonth(month);
    final end = AppDateUtils.endOfMonth(month);

    final query =
        await _expensesRef(uid)
            .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
            .where('date', isLessThanOrEqualTo: Timestamp.fromDate(end))
            .get();

    return query.docs.fold<double>(0, (sum, doc) {
      final data = doc.data();
      final amount = (data['amount'] as num?)?.toDouble() ?? 0;
      return sum + amount;
    });
  }
}
