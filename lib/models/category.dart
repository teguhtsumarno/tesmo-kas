enum CategoryType { income, expense }

class Category {
  final int? id;
  final String name;
  final CategoryType type;
  final String? icon;
  final bool isDefault;

  Category({
    this.id,
    required this.name,
    required this.type,
    this.icon,
    this.isDefault = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type.name,
      'icon': icon,
      'is_default': isDefault ? 1 : 0,
    };
  }

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'],
      name: map['name'],
      type: CategoryType.values.firstWhere((e) => e.name == map['type']),
      icon: map['icon'],
      isDefault: (map['is_default'] as int?) == 1,
    );
  }
}
