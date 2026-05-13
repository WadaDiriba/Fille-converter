import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import 'package:pdf/widgets.dart' as pw;
import 'package:image/image.dart' as img;
import 'package:archive/archive.dart';

class ConversionResult {
  final bool success;
  final String? outputPath;
  final String? error;

  ConversionResult({required this.success, this.outputPath, this.error});
}

class ConverterService {
  static Future<ConversionResult> convertFile(
    File inputFile,
    String targetFormat,
    Function(double)? onProgress,
  ) async {
    try {
      onProgress?.call(0.1);

      final inputExtension = inputFile.path.split('.').last.toLowerCase();

      switch (targetFormat.toLowerCase()) {
        case 'pdf':
          return await _convertToPdf(inputFile, inputExtension, onProgress);

        case 'jpg':
        case 'jpeg':
          return await _convertToImage(
            inputFile,
            inputExtension,
            'jpg',
            onProgress,
          );

        case 'png':
          return await _convertToImage(
            inputFile,
            inputExtension,
            'png',
            onProgress,
          );

        case 'txt':
          return await _convertToText(inputFile, inputExtension, onProgress);

        case 'zip':
          return await convertMultipleFilesToZip([inputFile], onProgress);

        default:
          return ConversionResult(
            success: false,
            error: 'Unsupported target format: $targetFormat',
          );
      }
    } catch (e) {
      return ConversionResult(success: false, error: e.toString());
    }
  }

  // ======================================================
  // PDF CONVERSION
  // ======================================================

  static Future<ConversionResult> _convertToPdf(
    File inputFile,
    String inputExtension,
    Function(double)? onProgress,
  ) async {
    try {
      onProgress?.call(0.2);

      final pdf = pw.Document();

      switch (inputExtension) {
        case 'txt':
        case 'rtf':
          final content = await inputFile.readAsString();

          pdf.addPage(
            pw.Page(
              build: (context) {
                return pw.Padding(
                  padding: const pw.EdgeInsets.all(20),
                  child: pw.Text(content),
                );
              },
            ),
          );
          break;

        case 'jpg':
        case 'jpeg':
        case 'png':
        case 'bmp':
        case 'webp':
          final bytes = await inputFile.readAsBytes();

          final image = pw.MemoryImage(bytes);

          pdf.addPage(
            pw.Page(
              build: (context) {
                return pw.Center(child: pw.Image(image));
              },
            ),
          );
          break;

        default:
          return ConversionResult(
            success: false,
            error: 'Cannot convert .$inputExtension to PDF',
          );
      }

      onProgress?.call(0.7);

      final outputPath = await _generateOutputPath('pdf');

      final outputFile = File(outputPath);

      await outputFile.writeAsBytes(await pdf.save());

      onProgress?.call(1.0);

      return ConversionResult(success: true, outputPath: outputPath);
    } catch (e) {
      return ConversionResult(success: false, error: e.toString());
    }
  }

  // ======================================================
  // IMAGE CONVERSION
  // ======================================================

  static Future<ConversionResult> _convertToImage(
    File inputFile,
    String inputExtension,
    String targetFormat,
    Function(double)? onProgress,
  ) async {
    try {
      onProgress?.call(0.2);

      switch (inputExtension) {
        case 'jpg':
        case 'jpeg':
        case 'png':
        case 'bmp':
        case 'webp':
          break;

        default:
          return ConversionResult(
            success: false,
            error: 'Cannot convert .$inputExtension to image',
          );
      }

      final bytes = await inputFile.readAsBytes();

      onProgress?.call(0.5);

      final outputPath = await _generateOutputPath(targetFormat);

      final result = await compute(_processImage, {
        'bytes': bytes,
        'targetFormat': targetFormat,
        'outputPath': outputPath,
      });

      onProgress?.call(1.0);

      return result;
    } catch (e) {
      return ConversionResult(success: false, error: e.toString());
    }
  }

  static ConversionResult _processImage(Map<String, dynamic> params) {
    try {
      final Uint8List bytes = params['bytes'];

      final String targetFormat = params['targetFormat'];

      final String outputPath = params['outputPath'];

      final image = img.decodeImage(bytes);

      if (image == null) {
        return ConversionResult(
          success: false,
          error: 'Failed to decode image',
        );
      }

      late List<int> encodedBytes;

      switch (targetFormat) {
        case 'jpg':
        case 'jpeg':
          encodedBytes = img.encodeJpg(image);
          break;

        case 'png':
          encodedBytes = img.encodePng(image);
          break;

        default:
          return ConversionResult(
            success: false,
            error: 'Unsupported image format',
          );
      }

      File(outputPath).writeAsBytesSync(encodedBytes);

      return ConversionResult(success: true, outputPath: outputPath);
    } catch (e) {
      return ConversionResult(
        success: false,
        error: 'Image processing failed: $e',
      );
    }
  }

  // ======================================================
  // TEXT CONVERSION
  // ======================================================

  static Future<ConversionResult> _convertToText(
    File inputFile,
    String inputExtension,
    Function(double)? onProgress,
  ) async {
    try {
      onProgress?.call(0.3);

      String content = '';

      switch (inputExtension) {
        case 'txt':
        case 'rtf':
          content = await inputFile.readAsString();
          break;

        default:
          return ConversionResult(
            success: false,
            error: 'Cannot convert .$inputExtension to text',
          );
      }

      final outputPath = await _generateOutputPath('txt');

      final outputFile = File(outputPath);

      await outputFile.writeAsString(content);

      onProgress?.call(1.0);

      return ConversionResult(success: true, outputPath: outputPath);
    } catch (e) {
      return ConversionResult(success: false, error: e.toString());
    }
  }

  // ======================================================
  // ZIP CONVERSION
  // ======================================================

  static Future<ConversionResult> convertMultipleFilesToZip(
    List<File> inputFiles,
    Function(double)? onProgress,
  ) async {
    try {
      onProgress?.call(0.1);

      final archive = Archive();

      for (int i = 0; i < inputFiles.length; i++) {
        final file = inputFiles[i];

        final bytes = await file.readAsBytes();

        final fileName = file.path.split('/').last;

        archive.addFile(ArchiveFile(fileName, bytes.length, bytes));

        onProgress?.call((i + 1) / inputFiles.length * 0.7);
      }

      final zipData = ZipEncoder().encode(archive);

      if (zipData == null) {
        return ConversionResult(success: false, error: 'Failed to create ZIP');
      }

      final outputPath = await _generateOutputPath('zip');

      final outputFile = File(outputPath);

      await outputFile.writeAsBytes(zipData);

      onProgress?.call(1.0);

      return ConversionResult(success: true, outputPath: outputPath);
    } catch (e) {
      return ConversionResult(success: false, error: e.toString());
    }
  }

  // ======================================================
  // OUTPUT PATH
  // ======================================================

  static Future<String> _generateOutputPath(String extension) async {
    final directory = await getApplicationDocumentsDirectory();

    final timestamp = DateTime.now().millisecondsSinceEpoch;

    return '${directory.path}/converted_$timestamp.$extension';
  }

  // ======================================================
  // SUPPORTED FORMATS
  // ======================================================

  static List<String> getSupportedFormats(String inputExtension) {
    switch (inputExtension.toLowerCase()) {
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'bmp':
      case 'webp':
        return ['pdf', 'jpg', 'png', 'zip'];

      case 'txt':
      case 'rtf':
        return ['pdf', 'txt', 'zip'];

      case 'pdf':
        return ['zip'];

      default:
        return ['zip'];
    }
  }
}
