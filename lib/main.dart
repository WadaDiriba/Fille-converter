import 'package:file_converter/screen/fileconverterpage.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const FileConverterApp());
}

class FileConverterApp extends StatelessWidget {
  const FileConverterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'File Converter',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const FileConverterPage(),
    );
  }
}
