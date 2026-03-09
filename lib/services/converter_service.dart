import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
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
          return await _convertToZip(inputFile, onProgress);
        default:
          return ConversionResult(
            success: false,
            error: 'Unsupported target format: $targetFormat',
          );
      }
    } catch (e) {
      return ConversionResult(success: false, error: 'Conversion failed: $e');
    }
  }

  static Future<ConversionResult> _convertToPdf(
    File inputFile,
    String inputExtension,
    Function(double)? onProgress,
  ) async {
    onProgress?.call(0.3);

    final pdf = pw.Document();

    switch (inputExtension) {
      case 'txt':
        final content = await inputFile.readAsString();
        pdf.addPage(
          pw.Page(
            build: (pw.Context context) =>
                pw.Text(content, style: const pw.TextStyle(fontSize: 12)),
          ),
        );
        break;

      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'bmp':
        final imageBytes = await inputFile.readAsBytes();
        final pdfImage = pw.MemoryImage(imageBytes);
        pdf.addPage(pw.Page(build: (pw.Context context) => pw.Image(pdfImage)));
        break;

      default:
        return ConversionResult(
          success: false,
          error: 'Cannot convert $inputExtension to PDF',
        );
    }

    onProgress?.call(0.7);

    final outputPath = '${inputFile.path.split('.').first}_converted.pdf';
    final outputFile = File(outputPath);
    await outputFile.writeAsBytes(await pdf.save());

    onProgress?.call(1.0);

    return ConversionResult(success: true, outputPath: outputPath);
  }

  static Future<ConversionResult> _convertToImage(
    File inputFile,
    String inputExtension,
    String targetFormat,
    Function(double)? onProgress,
  ) async {
    onProgress?.call(0.3);

    img.Image? image;

    switch (inputExtension) {
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'bmp':
      case 'webp':
        final imageBytes = await inputFile.readAsBytes();
        image = img.decodeImage(imageBytes);
        break;

      case 'pdf':
        return ConversionResult(
          success: false,
          error: 'PDF to image conversion requires additional setup',
        );

      default:
        return ConversionResult(
          success: false,
          error: 'Cannot convert $inputExtension to $targetFormat',
        );
    }

    if (image == null) {
      return ConversionResult(success: false, error: 'Failed to decode image');
    }

    onProgress?.call(0.7);

    final outputPath =
        '${inputFile.path.split('.').first}_converted.$targetFormat';

    switch (targetFormat) {
      case 'jpg':
      case 'jpeg':
        await File(outputPath).writeAsBytes(img.encodeJpg(image));
        break;
      case 'png':
        await File(outputPath).writeAsBytes(img.encodePng(image));
        break;
    }

    onProgress?.call(1.0);

    return ConversionResult(success: true, outputPath: outputPath);
  }

  static Future<ConversionResult> _convertToText(
    File inputFile,
    String inputExtension,
    Function(double)? onProgress,
  ) async {
    onProgress?.call(0.3);

    String content;

    switch (inputExtension) {
      case 'txt':
      case 'rtf':
        content = await inputFile.readAsString();
        break;

      default:
        return ConversionResult(
          success: false,
          error: 'Cannot convert $inputExtension to text',
        );
    }

    onProgress?.call(0.7);

    final outputPath = '${inputFile.path.split('.').first}_converted.txt';
    await File(outputPath).writeAsString(content);

    onProgress?.call(1.0);

    return ConversionResult(success: true, outputPath: outputPath);
  }

  static Future<ConversionResult> _convertToZip(
    File inputFile,
    Function(double)? onProgress,
  ) async {
    onProgress?.call(0.3);

    final archive = Archive();
    final fileName = inputFile.path.split('/').last;
    final fileBytes = await inputFile.readAsBytes();

    archive.addFile(ArchiveFile(fileName, fileBytes.length, fileBytes));

    onProgress?.call(0.7);

    final zipBytes = ZipEncoder().encode(archive);
    if (zipBytes == null) {
      return ConversionResult(
        success: false,
        error: 'Failed to create ZIP archive',
      );
    }

    final outputPath = '${inputFile.path.split('.').first}_converted.zip';
    await File(outputPath).writeAsBytes(zipBytes);

    onProgress?.call(1.0);

    return ConversionResult(success: true, outputPath: outputPath);
  }

  static List<String> getSupportedFormats(String inputExtension) {
    switch (inputExtension) {
      case 'pdf':
        return ['txt'];
      case 'txt':
      case 'rtf':
        return ['pdf'];
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'bmp':
      case 'webp':
        return ['pdf', 'jpg', 'jpeg', 'png'];
      default:
        return ['zip'];
    }
  }
}
