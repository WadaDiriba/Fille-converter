import 'dart:io';
import 'package:file_picker/file_picker.dart';

class FilePickerService {
  static Future<File?> pickFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: [
          'pdf',
          'doc',
          'docx',
          'txt',
          'rtf',
          'jpg',
          'jpeg',
          'png',
          'gif',
          'bmp',
          'webp',
          'mp4',
          'avi',
          'mov',
          'wmv',
          'flv',
          'mp3',
          'wav',
          'flac',
          'aac',
          'zip',
          'rar',
          '7z',
          'tar',
          'gz',
        ],
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        return File(result.files.single.path!);
      }
      return null;
    } catch (e) {
      throw Exception('Error picking file: $e');
    }
  }

  static Future<String?> getSavePath(String fileName, String extension) async {
    try {
      String? selectedDirectory = await FilePicker.platform.getDirectoryPath();
      if (selectedDirectory != null) {
        return '$selectedDirectory/${fileName}_converted.$extension';
      }
      return null;
    } catch (e) {
      throw Exception('Error getting save path: $e');
    }
  }

  static Future<Directory?> getApplicationDocumentsDirectory() async {
    try {
      return await getApplicationDocumentsDirectory();
    } catch (e) {
      throw Exception('Error getting documents directory: $e');
    }
  }

  static String getFileExtension(String filePath) {
    return filePath.split('.').last.toLowerCase();
  }

  static String getFileName(String filePath) {
    return filePath.split('/').last.split('.').first;
  }

  static bool isSupportedFileType(String filePath) {
    final extension = getFileExtension(filePath);
    final supportedExtensions = {
      'pdf',
      'doc',
      'docx',
      'txt',
      'rtf',
      'jpg',
      'jpeg',
      'png',
      'gif',
      'bmp',
      'webp',
      'mp4',
      'avi',
      'mov',
      'wmv',
      'flv',
      'mp3',
      'wav',
      'flac',
      'aac',
      'zip',
      'rar',
      '7z',
      'tar',
      'gz',
    };
    return supportedExtensions.contains(extension);
  }
}
 