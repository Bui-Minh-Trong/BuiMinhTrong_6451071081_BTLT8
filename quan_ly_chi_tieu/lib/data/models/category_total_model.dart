class CategoryTotal {
  final String categoryName;
  final double totalAmount;

  CategoryTotal({required this.categoryName, required this.totalAmount});

  factory CategoryTotal.fromMap(Map<String, dynamic> map) {
    return CategoryTotal(
      categoryName: map['categoryName'],
      totalAmount: map['totalAmount'] ?? 0.0,
    );
  }
}