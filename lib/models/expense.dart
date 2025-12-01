import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

/// In-memory representation of a single expense row inside Firestore.
class Expense extends Equatable {
  final String id;
  final String title;
  final double amount;
  final String category;
  final DateTime date;
  final String? note;

  const Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    this.note,
  });

  Expense copyWith({
    String? id,
    String? title,
    double? amount,
    String? category,
    DateTime? date,
    String? note,
  }) {
    return Expense(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      date: date ?? this.date,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'amount': amount,
      'category': category,
      'date': Timestamp.fromDate(date),
      'note': note,
    };
  }

  Map<String, dynamic> toSupabaseMap() {
    return {
      'title': title,
      'amount': amount,
      'category': category,
      'date': date.toIso8601String(),
      'note': note,
    };
  }

  factory Expense.fromMap(Map<String, dynamic> map) {
    final rawDate = map['date'];
    final parsedDate =
        (rawDate == null)
            ? DateTime.now()
            : DateTime.tryParse(rawDate.toString()) ?? DateTime.now();

    return Expense(
      id: (map['id'] ?? '').toString(), // Supabase returns id as String
      title: (map['title'] ?? 'Untitled').toString(),
      amount:
          (map['amount'] is int)
              ? (map['amount'] as int).toDouble()
              : (map['amount'] as num?)?.toDouble() ?? 0.0,
      category: (map['category'] ?? 'Other').toString(),
      date: parsedDate, // Supabase timestamp → String
      note: map['note']?.toString(),
    );
  }

  factory Expense.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    final timestamp = data['date'] as Timestamp?;
    return Expense(
      id: doc.id,
      title: (data['title'] as String?) ?? 'Untitled',
      amount: (data['amount'] as num?)?.toDouble() ?? 0,
      category: (data['category'] as String?) ?? 'Other',
      date: timestamp?.toDate() ?? DateTime.now(),
      note: data['note'] as String?,
    );
  }

  @override
  List<Object?> get props => [id, title, amount, category, date, note];
}
