import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../data/models/word_model.dart';
import '../data/repository/dictionary_repository.dart';

class DictionaryController {
  final DictionaryRepository _repository = DictionaryRepository();

  // Hàm này chạy khi mở màn hình. Kiểm tra nếu DB trống thì nạp file JSON.
  Future<void> initializeDataIfNeeded() async {
    bool isEmpty = await _repository.isDatabaseEmpty();
    if (isEmpty) {
      print('Database trống. Bắt đầu nạp dữ liệu từ JSON...');

      // Đọc file JSON từ thư mục assets
      String jsonString = await rootBundle.loadString('assets/data.json');
      List<dynamic> jsonList = jsonDecode(jsonString);

      //  Map thành List<Word>
      List<Word> words = jsonList.map((item) => Word(
          word: item['word'],
          meaning: item['meaning']
      )).toList();

      //  Đổ vào SQLite
      await _repository.importData(words);
      print('Nạp dữ liệu thành công!');
    } else {
      print('Database đã có dữ liệu, bỏ qua bước nạp JSON.');
    }
  }

  Future<List<Word>> searchWord(String keyword) {
    return _repository.search(keyword);
  }
}