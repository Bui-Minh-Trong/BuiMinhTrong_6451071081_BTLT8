class Expense {
  int? id;
  double amount;
  String note;
  int categoryId;
  String? categoryName;

  Expense({
    this.id,
    required this.amount,
    required this.note,
    required this.categoryId,
    this.categoryName,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amount': amount,
      'note': note,
      'categoryId': categoryId,
    };
  }

  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['id'],
      amount: map['amount'],
      note: map['note'],
      categoryName: map.containsKey('categoryName') ? map['categoryName'] : null,
      categoryId: map['categoryId'],
    );
  }
}