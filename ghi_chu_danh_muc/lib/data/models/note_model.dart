class Note {
  int? id;
  String title;
  String content;
  int categoryId;
  String? categoryName; // Dùng để hiển thị tên danh mục sau khi JOIN bảng

  Note({
    this.id,
    required this.title,
    required this.content,
    required this.categoryId,
    this.categoryName,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'categoryId': categoryId,
    };
  }

  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'],
      title: map['title'],
      content: map['content'],
      categoryName: map.containsKey('categoryName') ? map['categoryName'] : null,
      categoryId: map['categoryId'],
    );
  }
}