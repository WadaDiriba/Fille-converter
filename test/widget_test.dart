import 'package:flutter_test/flutter_test.dart';

import 'package:file_converter/main.dart';

void main() {
  testWidgets('File Converter app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const FileConverterApp());

    // Verify that the app title is displayed.
    expect(find.text('File Converter'), findsOneWidget);
    expect(find.text('Select File'), findsOneWidget);
  });
}
