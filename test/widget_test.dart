import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:openmarket_user_app/main.dart';

void main() {
  testWidgets('App starts and shows home page', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ProviderScope(child: OpenMarketApp()));

    // Wait for the app to settle
    await tester.pumpAndSettle();

    // Verify that our app shows the home page
    expect(find.text('오픈마켓'), findsOneWidget);
  });
}