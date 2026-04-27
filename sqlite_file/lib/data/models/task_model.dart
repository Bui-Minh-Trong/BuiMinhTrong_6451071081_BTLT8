class Task {
  int? id;
  String title;
  bool isDone;

  Task({this.id, required this.title, this.isDone = false});

  // Chuyển sang Map để lưu vào SQLite (Dùng 0 và 1 cho isDone)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'isDone': isDone ? 1 : 0,
    };
  }

  // Parse Map từ SQLite thành Object
  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      title: map['title'],
      isDone: map['isDone'] == 1,
    );
  }

  // --- Dành cho Backup JSON ---
  // JSON hỗ trợ kiểu boolean gốc (true/false)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'isDone': isDone,
    };
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      title: json['title'],
      isDone: json['isDone'],
    );
  }
}