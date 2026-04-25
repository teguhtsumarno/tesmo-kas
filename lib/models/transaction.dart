enum TransactionType { income, expense }

class FinanceTransaction {
  final int? id;
  final int headerId;
  final String title;
  final double amount;
  final TransactionType type;
  final String category;
  final String? note;
  final DateTime date;

  FinanceTransaction({
    this.id,
    required this.headerId,
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    this.note,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'header_id': headerId,
      'title': title,
      'amount': amount,
      'type': type.name,
      'category': category,
      'note': note,
      'date': date.toIso8601String(),
    };
  }

  factory FinanceTransaction.fromMap(Map<String, dynamic> map) {
    return FinanceTransaction(
      id: map['id'],
      headerId: map['header_id'],
      title: map['title'],
      amount: map['amount'],
      type: TransactionType.values.firstWhere((e) => e.name == map['type']),
      category: map['category'],
      note: map['note'],
      date: DateTime.parse(map['date']),
    );
  }
}
