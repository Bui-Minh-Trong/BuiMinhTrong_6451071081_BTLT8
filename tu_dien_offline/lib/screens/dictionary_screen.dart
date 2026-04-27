import 'package:flutter/material.dart';
import '../../data/models/word_model.dart';
import '../../common/widgets/student_header.dart';
import '../controller/dictionary_controller.dart';

class DictionaryScreen extends StatefulWidget {
  const DictionaryScreen({super.key});

  @override
  State<DictionaryScreen> createState() => _DictionaryScreenState();
}

class _DictionaryScreenState extends State<DictionaryScreen> {
  final DictionaryController _controller = DictionaryController();
  final TextEditingController _searchController = TextEditingController();

  List<Word> _results = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initApp();
  }

  Future<void> _initApp() async {
    // Đợi nạp JSON vào DB nếu là lần đầu tiên mở app
    await _controller.initializeDataIfNeeded();
    // Load danh sách từ mặc định lên
    _performSearch('');
    setState(() => _isLoading = false);
  }

  Future<void> _performSearch(String keyword) async {
    final results = await _controller.searchWord(keyword.toLowerCase().trim());
    setState(() {
      _results = results;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bài 5: Từ điển Offline')),
      body: Column(
        children: [
          const StudentHeader(),

          // Thanh tìm kiếm
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                  labelText: 'Nhập từ vựng cần tra (VD: hello, cat)...',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _searchController.clear();
                      _performSearch('');
                    },
                  )
              ),
              onChanged: _performSearch, // Tra từ ngay khi người dùng gõ phím (Real-time search)
            ),
          ),

          // Danh sách kết quả
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _results.isEmpty
                ? const Center(child: Text('Không tìm thấy từ này trong từ điển.'))
                : ListView.builder(
              itemCount: _results.length,
              itemBuilder: (context, index) {
                final word = _results[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Colors.blueAccent,
                      child: Icon(Icons.translate, color: Colors.white),
                    ),
                    title: Text(
                        word.word,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.blue)
                    ),
                    subtitle: Text(word.meaning, style: const TextStyle(fontSize: 16)),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}