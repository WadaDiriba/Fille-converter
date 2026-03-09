# File Converter App

A comprehensive Flutter file converter application that supports multiple file formats including PDF, images, documents, and archives.

## Features

- **File Selection**: Browse and select files from your device
- **Multiple Format Support**:
  - PDF files
  - Images (JPG, PNG, BMP, WEBP)
  - Documents (TXT, RTF, DOC, DOCX)
  - Archives (ZIP, RAR, 7Z, TAR, GZ)
  - Audio files (MP3, WAV, FLAC, AAC)
  - Video files (MP4, AVI, MOV, WMV, FLV)

- **Conversion Capabilities**:
  - Text files to PDF
  - Images to PDF
  - Images between formats (JPG ↔ PNG)
  - Any file to ZIP archive
  - Text extraction from supported formats

- **User Interface**:
  - Modern Material Design 3 UI
  - Real-time progress indicators
  - Error handling with user-friendly messages
  - Success notifications with output file paths

## Requirements

- Flutter SDK (>=3.10.7)
- Developer Mode enabled on Windows
- Sufficient disk space for converted files

## Setup Instructions

### 1. Enable Developer Mode (Windows)
- Open Settings
- Go to "Update & Security" → "For developers"
- Turn on "Developer Mode"
- Alternatively, run: `start ms-settings:developers`

### 2. Install Dependencies
```bash
flutter pub get
```

### 3. Run the App
```bash
flutter run
```

## Usage

1. **Select a File**: Click "Choose File" to browse and select a file
2. **Choose Output Format**: Select the desired conversion format from the dropdown
3. **Convert**: Click "Convert File" to start the conversion process
4. **Monitor Progress**: Watch the progress bar during conversion
5. **View Results**: Check the success message for the output file location

## Supported Conversions

| From | To |
|------|----|
| TXT, RTF | PDF |
| JPG, PNG, BMP, WEBP | PDF |
| JPG, PNG, BMP, WEBP | JPG, PNG |
| Any file | ZIP |

## Project Structure

```
lib/
├── main.dart                 # Main app entry point
├── services/
│   ├── file_picker_service.dart    # File selection utilities
│   └── converter_service.dart      # File conversion logic
└── test/
    └── widget_test.dart           # Widget tests
```

## Dependencies

- `file_picker`: File selection from device
- `pdf`: PDF creation and manipulation
- `printing`: PDF printing capabilities
- `image`: Image processing
- `archive`: Archive creation and extraction
- `path_provider`: File system access
- `permission_handler`: Device permissions
- `provider`: State management

## Error Handling

The app includes comprehensive error handling for:
- File selection errors
- Conversion failures
- Permission issues
- Invalid file formats
- Storage limitations

## Future Enhancements

- Cloud storage integration
- Batch conversion
- More format support
- Image editing capabilities
- OCR functionality for PDF to text conversion
