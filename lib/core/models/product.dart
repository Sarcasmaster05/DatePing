class Product {
  final int? id;
  final String name;
  final String category;
  final DateTime? manufacturingDate;
  final String expiryType; // 'Expiry Date' or 'Best Before'
  final DateTime expiryDate;
  final String? notes;
  final String? imagePath;
  final DateTime createdAt;

  const Product({
    this.id,
    required this.name,
    required this.category,
    this.manufacturingDate,
    required this.expiryType,
    required this.expiryDate,
    this.notes,
    this.imagePath,
    required this.createdAt,
  });

  int get daysRemaining {
    final today = DateTime.now();
    final expiry = DateTime(expiryDate.year, expiryDate.month, expiryDate.day);
    final now = DateTime(today.year, today.month, today.day);
    return expiry.difference(now).inDays;
  }

  ExpiryStatus get status {
    final days = daysRemaining;
    if (days < 0) return ExpiryStatus.expired;
    if (days <= 7) return ExpiryStatus.critical;
    if (days <= 30) return ExpiryStatus.warning;
    return ExpiryStatus.safe;
  }

  bool get isExpired => daysRemaining < 0;
  bool get isExpiringSoon => daysRemaining >= 0 && daysRemaining <= 30;

  Product copyWith({
    int? id,
    String? name,
    String? category,
    DateTime? manufacturingDate,
    String? expiryType,
    DateTime? expiryDate,
    String? notes,
    String? imagePath,
    DateTime? createdAt,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      manufacturingDate: manufacturingDate ?? this.manufacturingDate,
      expiryType: expiryType ?? this.expiryType,
      expiryDate: expiryDate ?? this.expiryDate,
      notes: notes ?? this.notes,
      imagePath: imagePath ?? this.imagePath,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'manufacturing_date': manufacturingDate?.toIso8601String(),
      'expiry_type': expiryType,
      'expiry_date': expiryDate.toIso8601String(),
      'notes': notes,
      'image_path': imagePath,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] as int?,
      name: map['name'] as String,
      category: map['category'] as String,
      manufacturingDate: map['manufacturing_date'] != null
          ? DateTime.parse(map['manufacturing_date'] as String)
          : null,
      expiryType: map['expiry_type'] as String,
      expiryDate: DateTime.parse(map['expiry_date'] as String),
      notes: map['notes'] as String?,
      imagePath: map['image_path'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  @override
  String toString() =>
      'Product(id: $id, name: $name, category: $category, expiryDate: $expiryDate)';
}

enum ExpiryStatus { safe, warning, critical, expired }
