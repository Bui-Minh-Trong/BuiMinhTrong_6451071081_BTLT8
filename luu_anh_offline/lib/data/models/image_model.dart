class LocalImage {
  int? id;
  String path;

  LocalImage({this.id, required this.path});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'path': path,
    };
  }

  factory LocalImage.fromMap(Map<String, dynamic> map) {
    return LocalImage(
      id: map['id'],
      path: map['path'],
    );
  }
}