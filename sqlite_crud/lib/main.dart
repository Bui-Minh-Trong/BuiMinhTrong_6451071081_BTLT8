import 'package:flutter/material.dart';
import 'app/app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized(); // Bắt buộc phải có khi dùng SQLite
  runApp(const MyApp());
}