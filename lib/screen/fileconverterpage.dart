import 'dart:io';
import 'package:file_converter/constants/app_color.dart';
import 'package:file_converter/constants/appconstants.dart';
import 'package:file_converter/screen/drabar.dart';

import 'package:file_converter/services/converter_service.dart';
import 'package:file_converter/services/file_picker_service.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

class FileConverterPage extends StatefulWidget {
  const FileConverterPage({super.key});
  @override
  State<FileConverterPage> createState() => _FileConverterPageState();
}

class _FileConverterPageState extends State<FileConverterPage> {
  List<File> _selectedFiles = [];
  String? _selectedFormat;
  bool _isConverting = false;
  double _progress = 0.0;
  String? _errorMessage;
  String? _successMessage;

  Future<void> _pickFile({bool allowMultiple = false}) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: allowMultiple,
        type: FileType.custom,
        allowedExtensions: [
          'jpg',
          'jpeg',
          'png',
          'webp',
          'bmp',
          'pdf',
          'txt',
          'rtf',
          'doc',
          'docx',
          'mp4',
          'mp3',
          'wav',
          'zip',
        ],
      );

      if (result != null) {
        if (allowMultiple) {
          final files = result.paths
              .where((path) => path != null)
              .map((path) => File(path!))
              .toList();

          setState(() {
            _selectedFiles = files;

            if (files.isNotEmpty) {
              _selectedFormat = 'zip';
            }

            _errorMessage = null;
            _successMessage = null;
          });
        } else {
          final file = File(result.files.single.path!);

          setState(() {
            _selectedFiles = [file];

            _selectedFormat = null;

            _errorMessage = null;
            _successMessage = null;
          });
        }
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error picking file: $e';
      });
    }
  }

  Future<void> _convertFile() async {
    if (_selectedFiles.isEmpty || _selectedFormat == null) return;

    setState(() {
      _isConverting = true;
      _progress = 0.0;
      _errorMessage = null;
      _successMessage = null;
    });

    try {
      final result = await ConverterService.convertMultipleFilesToZip(
        _selectedFiles,
        (progress) {
          setState(() {
            _progress = progress;
          });
        },
      );

      if (result.success) {
        setState(() {
          _successMessage =
              'File converted successfully!\nSaved to: ${result.outputPath}';
          _isConverting = false;
        });
      } else {
        setState(() {
          _errorMessage = result.error ?? 'Conversion failed';
          _isConverting = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Conversion error: $e';
        _isConverting = false;
      });
    }
  }

  List<String> _getAvailableFormats() {
    if (_selectedFiles.isEmpty) return [];

    final extension = FilePickerService.getFileExtension(
      _selectedFiles.first.path,
    );
    return ConverterService.getSupportedFormats(extension);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: AppColor.mainColor,
        title: Row(
          children: [
            Image.asset('lib/assets/logo.png', height: 32, width: 32),
            const SizedBox(width: 8),
            const Text(AppConstants.appName),
          ],
        ),
      ),
      drawer: Drabar(),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Select File',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (_selectedFiles.isNotEmpty) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColor.mainColor,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColor.mainColor),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.insert_drive_file,
                                color: AppColor.text1Color,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _selectedFiles.first.path.split('/').last,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      ElevatedButton.icon(
                        onPressed: _isConverting ? null : _pickFile,
                        icon: const Icon(Icons.folder_open),
                        label: const Text('Choose File'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColor.mainColor,
                          foregroundColor: AppColor.text2Color,
                          minimumSize: const Size(double.infinity, 48),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Format Selection Section
              if (_selectedFiles.isNotEmpty) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Convert To',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          value: _selectedFormat,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            hintText: 'Select output format',
                          ),
                          items: _getAvailableFormats().map((format) {
                            return DropdownMenuItem(
                              value: format.toUpperCase(),
                              child: Text(format.toUpperCase()),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedFormat = value;
                              _errorMessage = null;
                              _successMessage = null;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),
              ],

              // Convert Button
              if (_selectedFiles.isNotEmpty && _selectedFormat != null) ...[
                ElevatedButton.icon(
                  onPressed: _isConverting ? null : _convertFile,
                  icon: _isConverting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.transform),
                  label: Text(_isConverting ? 'Converting...' : 'Convert File'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColor.mainColor,
                    foregroundColor: AppColor.text2Color,
                    minimumSize: const Size(double.infinity, 48),
                  ),
                ),
              ],

              const SizedBox(height: 16),

              // Progress Indicator
              if (_isConverting) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        LinearProgressIndicator(value: _progress),
                        const SizedBox(height: 8),
                        Text('${(_progress * 100).toStringAsFixed(1)}%'),
                      ],
                    ),
                  ),
                ),
              ],

              // Messages
              if (_errorMessage != null) ...[
                Card(
                  color: AppColor.errorColor.withValues(alpha: 0.1),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        const Icon(Icons.error, color: AppColor.errorColor),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: const TextStyle(color: AppColor.text1Color),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],

              if (_successMessage != null) ...[
                Card(
                  color: AppColor.mainColor.withValues(alpha: 0.1),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.check_circle,
                          color: AppColor.errorColor,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _successMessage!,

                            textAlign: TextAlign.center,
                            style: const TextStyle(color: AppColor.text1Color),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
