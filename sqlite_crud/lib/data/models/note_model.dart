class Note {
  int? id;
  String title;
  String content;

  Note({this.id, required this.title, required this.content});

  // Chuyển Object thành Map để lưu vào SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
    };
  }

  // Chuyển Map từ SQLite thành Object
  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'],
      title: map['title'],
      content: map['content'],
    );
  }
}