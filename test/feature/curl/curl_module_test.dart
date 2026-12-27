import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/feature/curl/apptrace_feature_curl.dart';

void main() {
  testWidgets(
    'CurlTab builds with a palette and enables send for a valid curl',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: CurlTab(palette: AppTracePalette.light)),
        ),
      );

      expect(find.text('Send cURL'), findsOneWidget);
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );

      await tester.enterText(
        find.byType(TextField),
        'curl https://api.example.com/v1/health',
      );
      await tester.pump();

      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNotNull,
      );
      expect(
        find.text('GET https://api.example.com/v1/health • 0 header(s)'),
        findsOneWidget,
      );
    },
  );

  testWidgets('CurlTab shows invalid URL message for non-http input', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: CurlTab(palette: AppTracePalette.light)),
      ),
    );

    await tester.enterText(find.byType(TextField), 'curl ftp://example.com');
    await tester.pump();

    expect(
      find.text('Could not find a valid http/https URL in cURL'),
      findsOneWidget,
    );
  });
}
