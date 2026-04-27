class Student {
  int? id;
  String name;
  String? enrolledCourses; // Chuỗi gộp tên các môn học để hiển thị lên giao diện

  Student({this.id, required this.name, this.enrolledCourses});

  Map<String, dynamic> toMap() => {'id': id, 'name': name};

  factory Student.fromMap(Map<String, dynamic> map) {
    return Student(
      id: map['id'],
      name: map['name'],
      enrolledCourses: map['enrolledCourses'],
    );
  }
}