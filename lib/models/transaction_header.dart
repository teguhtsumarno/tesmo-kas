class TransactionHeader {
  final int? id;
  final String name;
  final String? description;
  final double initialBalance;
  final DateTime createdAt;

  TransactionHeader({
    this.id,
    required this.name,
    this.description,
    this.initialBalance = 0,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'initial_balance': initialBalance,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory TransactionHeader.fromMap(Map<String, dynamic> map) {
    return TransactionHeader(
      id: map['id'],
      name: map['name'],
      description: map['description'],
      initialBalance: (map['initial_balance'] as num?)?.toDouble() ?? 0,
      createdAt: DateTime.parse(map['created_at']),
    );
  }
}
