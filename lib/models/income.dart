import 'package:equatable/equatable.dart';

/// Represents a single income entry stored in Supabase.
class Income extends Equatable {
  final String id;
  final String title;
  final double amount;
  final String category;
  final DateTime date;
  final String? note;

  const Income({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    this.note,
  });

  Income copyWith({
    String? id,
    String? title,
    double? amount,
    String? category,
    DateTime? date,
    String? note,
  }) {
    return Income(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      date: date ?? this.date,
      note: note ?? this.note,
    );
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

  factory Income.fromMap(Map<String, dynamic> data) {
    final rawDate = data['date'];
    final parsedDate = (rawDate == null)
        ? DateTime.now()
        : DateTime.tryParse(rawDate.toString()) ?? DateTime.now();

    return Income(
      id: (data['id'] ?? '').toString(),
      title: (data['title'] ?? 'Untitled').toString(),
      amount:
          (data['amount'] is int)
              ? (data['amount'] as int).toDouble()
              : (data['amount'] as num?)?.toDouble() ?? 0.0,
      category: (data['category'] ?? 'Other').toString(),
      date: parsedDate,
      note: data['note']?.toString(),
    );
  }

  @override
  List<Object?> get props => [id, title, amount, category, date, note];
}

